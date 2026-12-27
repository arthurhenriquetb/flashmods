#include <jni.h>
#include <android/bitmap.h>
#include <dlfcn.h>
#include <cstdint>
#include <cstdio>
#include <cstring>
#include <string>
#include <vector>
#include <map>
#include <algorithm>
#include "libretro.h"

static void* lib=nullptr;
static decltype(&retro_init) initCore;
static decltype(&retro_deinit) deinitCore;
static decltype(&retro_set_environment) setEnvironment;
static decltype(&retro_set_video_refresh) setVideo;
static decltype(&retro_set_audio_sample) setAudio;
static decltype(&retro_set_audio_sample_batch) setAudioBatch;
static decltype(&retro_set_input_poll) setPoll;
static decltype(&retro_set_input_state) setInput;
static decltype(&retro_get_system_info) systemInfo;
static decltype(&retro_get_system_av_info) avInfo;
static decltype(&retro_load_game) loadGame;
static decltype(&retro_unload_game) unloadGame;
static decltype(&retro_run) runCore;
static decltype(&retro_get_memory_data) memData;
static decltype(&retro_get_memory_size) memSize;
static decltype(&retro_set_controller_port_device) controller;
static bool initialized=false,loaded=false;
static std::string dir,savePath;
static std::vector<uint8_t> rom;
static std::map<std::string,std::string> vars;
static retro_pixel_format format=RETRO_PIXEL_FORMAT_0RGB1555;
static uint32_t* pixel=nullptr;
static size_t stride=240;
static int mask=0;
static int16_t samples[8192];
static size_t nsamples=0;
static bool env(unsigned cmd,void* data){
    switch(cmd){
        case RETRO_ENVIRONMENT_GET_CAN_DUPE:*(bool*)data=true;return true;
        case RETRO_ENVIRONMENT_SET_PIXEL_FORMAT:format=*(retro_pixel_format*)data;return format==RETRO_PIXEL_FORMAT_XRGB8888||format==RETRO_PIXEL_FORMAT_RGB565||format==RETRO_PIXEL_FORMAT_0RGB1555;
        case RETRO_ENVIRONMENT_GET_SYSTEM_DIRECTORY:
        case RETRO_ENVIRONMENT_GET_SAVE_DIRECTORY:*(const char**)data=dir.c_str();return true;
        case RETRO_ENVIRONMENT_GET_VARIABLE:{
            auto* v=(retro_variable*)data;auto it=vars.find(v->key);v->value=it==vars.end()?nullptr:it->second.c_str();return it!=vars.end();
        }
        case RETRO_ENVIRONMENT_SET_VARIABLES:{
            for(auto* v=(const retro_variable*)data;v&&v->key;++v){std::string value=v->value?v->value:"";auto sep=value.find("; ");if(sep!=std::string::npos)value=value.substr(sep+2);auto bar=value.find('|');if(bar!=std::string::npos)value.resize(bar);vars[v->key]=value;}return true;
        }
        case RETRO_ENVIRONMENT_GET_VARIABLE_UPDATE:*(bool*)data=false;return true;
        case RETRO_ENVIRONMENT_GET_CORE_OPTIONS_VERSION:*(unsigned*)data=0;return true;
        case RETRO_ENVIRONMENT_GET_LANGUAGE:*(unsigned*)data=RETRO_LANGUAGE_ENGLISH;return true;
        case RETRO_ENVIRONMENT_SET_INPUT_DESCRIPTORS:
        case RETRO_ENVIRONMENT_SET_CONTROLLER_INFO:
        case RETRO_ENVIRONMENT_SET_GEOMETRY:
        case RETRO_ENVIRONMENT_SET_SUPPORT_NO_GAME:return true;
        case RETRO_ENVIRONMENT_GET_AUDIO_VIDEO_ENABLE:*(int*)data=3;return true;
        case RETRO_ENVIRONMENT_GET_FASTFORWARDING:*(bool*)data=false;return true;
        case RETRO_ENVIRONMENT_GET_INPUT_BITMASKS:return true;
        default:return false;
    }
}
static void video(const void* data,unsigned w,unsigned h,size_t pitch){
    if(!pixel||!data||!w||!h||data==RETRO_HW_FRAME_BUFFER_VALID)return;
    for(unsigned y=0;y<160;y++){
        auto* row=(const uint8_t*)data+(size_t)(y*h/160)*pitch;
        for(unsigned x=0;x<240;x++){
            unsigned sx=x*w/240,r,g,b;
            if(format==RETRO_PIXEL_FORMAT_XRGB8888){uint32_t q=((const uint32_t*)row)[sx];r=(q>>16)&255;g=(q>>8)&255;b=q&255;}
            else {uint16_t q=((const uint16_t*)row)[sx];if(format==RETRO_PIXEL_FORMAT_RGB565){r=(q>>11)&31;g=(q>>5)&63;b=q&31;g=(g<<2)|(g>>4);}else{r=(q>>10)&31;g=(q>>5)&31;b=q&31;g=(g<<3)|(g>>2);}r=(r<<3)|(r>>2);b=(b<<3)|(b>>2);}
            pixel[y*stride+x]=0xff000000u|(b<<16)|(g<<8)|r;
        }
    }
}
static void audioOne(int16_t l,int16_t r){if(nsamples+2<=8192){samples[nsamples++]=l;samples[nsamples++]=r;}}
static size_t audioBatch(const int16_t* in,size_t frames){size_t n=std::min(frames,(8192-nsamples)/2);memcpy(samples+nsamples,in,n*4);nsamples+=n*2;return frames;}
static void poll(){}
static int16_t input(unsigned port,unsigned device,unsigned index,unsigned id){if(port||device!=RETRO_DEVICE_JOYPAD||index)return 0;if(id==RETRO_DEVICE_ID_JOYPAD_MASK)return (int16_t)mask;return id<16&&((mask>>id)&1);}
static std::string str(JNIEnv* e,jstring s){const char* p=e->GetStringUTFChars(s,nullptr);std::string r(p?p:"");if(p)e->ReleaseStringUTFChars(s,p);return r;}
static void persist(){if(!loaded)return;size_t n=memSize(RETRO_MEMORY_SAVE_RAM);void* data=memData(RETRO_MEMORY_SAVE_RAM);if(!data||!n)return;std::string tmp=savePath+".tmp";FILE* f=fopen(tmp.c_str(),"wb");if(f){bool ok=fwrite(data,1,n,f)==n;ok=fclose(f)==0&&ok;if(ok)rename(tmp.c_str(),savePath.c_str());else remove(tmp.c_str());}}
static void closeCore(){if(loaded){unloadGame();loaded=false;}if(initialized){deinitCore();initialized=false;}if(lib){dlclose(lib);lib=nullptr;}rom.clear();vars.clear();}
#define SYMBOL(f,n) f=reinterpret_cast<decltype(f)>(dlsym(lib,n));if(!f){closeCore();return nullptr;}
extern "C" JNIEXPORT jdoubleArray JNICALL Java_br_com_htba_gba_MainActivity_loadCore(JNIEnv* e,jclass,jstring rp,jstring sp,jstring sd){
    closeCore();dir=str(e,sd);savePath=str(e,sp);std::string path=str(e,rp);
    format=RETRO_PIXEL_FORMAT_0RGB1555;mask=0;nsamples=0;
    lib=dlopen("libmgba_libretro.so",RTLD_NOW|RTLD_LOCAL);if(!lib)return nullptr;
    SYMBOL(initCore,"retro_init");SYMBOL(deinitCore,"retro_deinit");SYMBOL(setEnvironment,"retro_set_environment");SYMBOL(setVideo,"retro_set_video_refresh");SYMBOL(setAudio,"retro_set_audio_sample");SYMBOL(setAudioBatch,"retro_set_audio_sample_batch");SYMBOL(setPoll,"retro_set_input_poll");SYMBOL(setInput,"retro_set_input_state");SYMBOL(systemInfo,"retro_get_system_info");SYMBOL(avInfo,"retro_get_system_av_info");SYMBOL(loadGame,"retro_load_game");SYMBOL(unloadGame,"retro_unload_game");SYMBOL(runCore,"retro_run");SYMBOL(memData,"retro_get_memory_data");SYMBOL(memSize,"retro_get_memory_size");SYMBOL(controller,"retro_set_controller_port_device");
    FILE* f=fopen(path.c_str(),"rb");if(!f){closeCore();return nullptr;}fseek(f,0,SEEK_END);long size=ftell(f);rewind(f);if(size<192||size>32*1024*1024){fclose(f);closeCore();return nullptr;}rom.resize(size);bool ok=fread(rom.data(),1,size,f)==(size_t)size;fclose(f);if(!ok){closeCore();return nullptr;}
    setEnvironment(env);setVideo(video);setAudio(audioOne);setAudioBatch(audioBatch);setPoll(poll);setInput(input);initCore();initialized=true;
    retro_system_info info={};systemInfo(&info);retro_game_info game={};game.path=path.c_str();if(!info.need_fullpath){game.data=rom.data();game.size=rom.size();}
    if(!loadGame(&game)){closeCore();return nullptr;}loaded=true;controller(0,RETRO_DEVICE_JOYPAD);
    size_t n=memSize(RETRO_MEMORY_SAVE_RAM);void* data=memData(RETRO_MEMORY_SAVE_RAM);f=fopen(savePath.c_str(),"rb");if(f){if(data&&n){fseek(f,0,SEEK_END);long s=ftell(f);rewind(f);if(s>0&&(size_t)s<=n)fread(data,1,s,f);}fclose(f);}
    retro_system_av_info av={};avInfo(&av);jdouble rates[]={av.timing.fps,av.timing.sample_rate};jdoubleArray out=e->NewDoubleArray(2);e->SetDoubleArrayRegion(out,0,2,rates);return out;
}
extern "C" JNIEXPORT jint JNICALL Java_br_com_htba_gba_MainActivity_emulate(JNIEnv* e,jclass,jobject bitmap,jint buttons,jshortArray audio){
    if(!loaded)return 0;AndroidBitmapInfo info={};void* p=nullptr;
    if(AndroidBitmap_getInfo(e,bitmap,&info)!=ANDROID_BITMAP_RESULT_SUCCESS||info.format!=ANDROID_BITMAP_FORMAT_RGBA_8888||info.width!=240||info.height!=160)return 0;
    if(AndroidBitmap_lockPixels(e,bitmap,&p)!=ANDROID_BITMAP_RESULT_SUCCESS)return 0;
    pixel=(uint32_t*)p;stride=info.stride/4;mask=buttons;nsamples=0;runCore();pixel=nullptr;AndroidBitmap_unlockPixels(e,bitmap);
    jsize n=std::min((jsize)nsamples,e->GetArrayLength(audio));if(n)e->SetShortArrayRegion(audio,0,n,(const jshort*)samples);return n;
}
extern "C" JNIEXPORT void JNICALL Java_br_com_htba_gba_MainActivity_saveCore(JNIEnv*,jclass){persist();}
extern "C" JNIEXPORT void JNICALL Java_br_com_htba_gba_MainActivity_unloadCore(JNIEnv*,jclass){closeCore();}
