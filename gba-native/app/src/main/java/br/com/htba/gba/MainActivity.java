package br.com.htba.gba;

import android.app.Activity;
import android.content.*;
import android.database.Cursor;
import android.graphics.*;
import android.media.*;
import android.net.Uri;
import android.os.*;
import android.provider.OpenableColumns;
import android.view.*;
import android.widget.*;
import java.io.*;
import java.security.MessageDigest;
import java.util.Locale;

public class MainActivity extends Activity {
    static { System.loadLibrary("gba_bridge"); }
    private static native double[] loadCore(String rom, String saveFile, String dir);
    private static native int emulate(Bitmap bitmap, int buttons, short[] audio);
    private static native void saveCore();
    private static native void unloadCore();
    private static final int B=1<<0, SELECT=1<<2, START=1<<3, UP=1<<4, DOWN=1<<5, LEFT=1<<6, RIGHT=1<<7, A=1<<8, L=1<<10, R=1<<11;
    private volatile int leftMask, rightMask, keyMask;
    private volatile boolean foreground, stopping;
    private Thread worker;
    private SurfaceView screen;
    private Uri romUri;
    private boolean picking;
    private LinearLayout home;
    private final int IN=0xFFBDBDBD;
    private final int OUT=0xFFAAAAAA;

    @Override public void onCreate(Bundle state) {
        super.onCreate(state);
        getWindow().addFlags(WindowManager.LayoutParams.FLAG_KEEP_SCREEN_ON);
        immersive();
        showHome();
        if(getIntent()!=null && Intent.ACTION_VIEW.equals(getIntent().getAction()) && getIntent().getData()!=null) open(getIntent().getData());
        else choose();
    }
    private void immersive(){
        getWindow().getDecorView().setSystemUiVisibility(5894|View.SYSTEM_UI_FLAG_LAYOUT_STABLE|View.SYSTEM_UI_FLAG_LAYOUT_HIDE_NAVIGATION|View.SYSTEM_UI_FLAG_LAYOUT_FULLSCREEN);
    }
    @Override public void onWindowFocusChanged(boolean f){super.onWindowFocusChanged(f);if(f)immersive();else clearKeys();}
    private void showHome(){
        home=new LinearLayout(this);
        home.setOrientation(LinearLayout.VERTICAL); home.setGravity(Gravity.CENTER);home.setBackgroundColor(Color.BLACK);
        Button b=new Button(this);b.setText("Abrir arquivo .gba");b.setOnClickListener(v->choose());
        home.addView(b,new LinearLayout.LayoutParams(-2,-2));setContentView(home);
    }
    private void choose(){
        if(picking)return;
        Intent i=new Intent(Intent.ACTION_OPEN_DOCUMENT);
        i.addCategory(Intent.CATEGORY_OPENABLE);i.setType("*/*");
        i.putExtra(Intent.EXTRA_LOCAL_ONLY,true);
        i.addFlags(Intent.FLAG_GRANT_READ_URI_PERMISSION);
        try{picking=true;startActivityForResult(i,1);}catch(Exception e){picking=false;Toast.makeText(this,"Gerenciador de arquivos indisponível",Toast.LENGTH_LONG).show();}
    }
    @Override protected void onActivityResult(int r,int c,Intent d){
        super.onActivityResult(r,c,d);if(r==1){picking=false;if(c==RESULT_OK&&d!=null&&d.getData()!=null)open(d.getData());}
    }
    @Override protected void onNewIntent(Intent i){super.onNewIntent(i);setIntent(i);if(Intent.ACTION_VIEW.equals(i.getAction())&&i.getData()!=null)open(i.getData());}
    private void clearKeys(){leftMask=rightMask=keyMask=0;}
    private void stopWorker(){
        stopping=true;clearKeys();
        Thread old=worker;
        if(old!=null){old.interrupt();try{old.join(1800);}catch(InterruptedException ignored){}}
        if(old!=null&&old.isAlive())throw new IllegalStateException("Emulador ainda encerrando");
        worker=null;
    }
    private void open(Uri uri){
        try{stopWorker();}catch(Exception e){Toast.makeText(this,e.getMessage(),Toast.LENGTH_LONG).show();return;}
        romUri=uri;stopping=false;
        LinearLayout root=new LinearLayout(this);
        root.setBackgroundColor(Color.BLACK);root.setOrientation(LinearLayout.HORIZONTAL);root.setGravity(Gravity.CENTER_VERTICAL);
        Pad left=new Pad(true),right=new Pad(false);
        screen=new SurfaceView(this);screen.setBackgroundColor(Color.TRANSPARENT);
        root.addView(left,new LinearLayout.LayoutParams(0,-1,22));
        root.addView(screen,new LinearLayout.LayoutParams(0,-1,56));
        root.addView(right,new LinearLayout.LayoutParams(0,-1,22));
        setContentView(root);immersive();
        SurfaceHolder holder=screen.getHolder();
        worker=new Thread(()->play(uri,holder),"GBA");worker.start();
    }
    private String name(Uri uri){
        try(Cursor c=getContentResolver().query(uri,new String[]{OpenableColumns.DISPLAY_NAME},null,null,null)){if(c!=null&&c.moveToFirst())return c.getString(0);}catch(Exception ignored){}
        return uri.getLastPathSegment();
    }
    private File readRom(Uri uri) throws Exception{
        File f=new File(getCacheDir(),"incoming.gba");
        String n=name(uri);boolean extension=n!=null&&n.toLowerCase(Locale.ROOT).endsWith(".gba");
        try(InputStream in=getContentResolver().openInputStream(uri);OutputStream out=new FileOutputStream(f)){
            if(in==null)throw new IOException("Arquivo indisponível");
            byte[] buf=new byte[65536];int count,total=0;
            while((count=in.read(buf))!=-1){if(count==0)continue;total+=count;if(total>32*1024*1024)throw new IOException("Arquivo grande demais");out.write(buf,0,count);}
            if(total<192)throw new IOException("ROM inválida");
        }
        if(!extension){try(RandomAccessFile r=new RandomAccessFile(f,"r")){r.seek(0xB2);if(r.read()!=0x96)throw new IOException("Selecione um arquivo .gba");}}
        return f;
    }
    private String digest(File f)throws Exception{
        MessageDigest m=MessageDigest.getInstance("SHA-256");
        try(InputStream in=new FileInputStream(f)){byte[] b=new byte[65536];int n;while((n=in.read(b))>0)m.update(b,0,n);}
        StringBuilder s=new StringBuilder();for(byte b:m.digest())s.append(String.format(Locale.ROOT,"%02x",b&255));return s.toString();
    }
    private AudioTrack audio(int rate){
        AudioTrack track=null;
        try{
            int min=AudioTrack.getMinBufferSize(rate,AudioFormat.CHANNEL_OUT_STEREO,AudioFormat.ENCODING_PCM_16BIT);
            if(min<=0)return null;
            // A stereo PCM16 frame is exactly four bytes. AudioTrack rejects unaligned sizes.
            int bytes=Math.max(min, (int)Math.ceil(rate*0.12)*4);
            bytes=(bytes+3)&~3;
            track=new AudioTrack(AudioManager.STREAM_MUSIC,rate,AudioFormat.CHANNEL_OUT_STEREO,AudioFormat.ENCODING_PCM_16BIT,bytes,AudioTrack.MODE_STREAM);
            if(track.getState()==AudioTrack.STATE_INITIALIZED)return track;
        }catch(RuntimeException ex){android.util.Log.w("GBA","Audio unavailable",ex);}
        if(track!=null)try{track.release();}catch(RuntimeException ignored){}
        return null;
    }
    private AudioTrack closeAudio(AudioTrack track){
        if(track!=null){try{track.stop();}catch(RuntimeException ignored){}try{track.release();}catch(RuntimeException ignored){}}
        return null;
    }
    private void play(Uri uri,SurfaceHolder holder){
        Bitmap bitmap=Bitmap.createBitmap(240,160,Bitmap.Config.ARGB_8888);
        AudioTrack audio=null;boolean loaded=false,playing=false;
        Paint paint=new Paint();paint.setFilterBitmap(false);Rect dest=new Rect();
        try{
            File rom=readRom(uri),saves=new File(getFilesDir(),"saves");saves.mkdirs();
            String save=new File(saves,digest(rom)+".sav").getAbsolutePath();
            double[] av=loadCore(rom.getAbsolutePath(),save,getFilesDir().getAbsolutePath());
            if(av==null||av.length<2||av[0]<=0||av[1]<=0)throw new IOException("Não foi possível iniciar o núcleo mGBA");
            loaded=true;audio=audio((int)Math.round(av[1]));
            long frame=(long)(1000000000.0/av[0]),deadline=System.nanoTime(),lastSave=deadline;
            short[] samples=new short[8192];
            while(!stopping){
                if(!foreground||!holder.getSurface().isValid()){
                    if(playing){if(audio!=null){try{audio.pause();audio.flush();}catch(RuntimeException ex){audio=closeAudio(audio);}}saveCore();playing=false;}
                    try{Thread.sleep(40);}catch(InterruptedException ignored){}
                    deadline=System.nanoTime();continue;
                }
                if(!playing){if(audio!=null)try{audio.play();}catch(RuntimeException ex){audio=closeAudio(audio);}playing=true;deadline=System.nanoTime();}
                int count=emulate(bitmap,leftMask|rightMask|keyMask,samples);
                if(audio!=null&&count>=2){try{int written=audio.write(samples,0,Math.min(count,samples.length)&~1,AudioTrack.WRITE_NON_BLOCKING);if(written<0)audio=closeAudio(audio);}catch(RuntimeException ex){audio=closeAudio(audio);}}
                Canvas c=null;
                try{
                    c=Build.VERSION.SDK_INT>=26?holder.lockHardwareCanvas():holder.lockCanvas();
                    if(c!=null){c.drawColor(Color.BLACK);int w=c.getWidth(),h=c.getHeight();float scale=Math.min(w/240f,h/160f);int dw=Math.round(240*scale),dh=Math.round(160*scale);dest.set((w-dw)/2,(h-dh)/2,(w+dw)/2,(h+dh)/2);c.drawBitmap(bitmap,null,dest,paint);}
                }catch(Exception ignored){}finally{if(c!=null)try{holder.unlockCanvasAndPost(c);}catch(Exception ignored){}}
                long now=System.nanoTime();if(now-lastSave>5_000_000_000L){saveCore();lastSave=now;}
                deadline+=frame;long wait=deadline-now;
                if(wait>0)try{Thread.sleep(wait/1000000L,(int)(wait%1000000L));}catch(InterruptedException ignored){}
                else if(wait<-4*frame)deadline=now;
            }
        }catch(Exception e){if(!stopping)runOnUiThread(()->{Toast.makeText(this,e.getMessage(),Toast.LENGTH_LONG).show();showHome();});}
        finally{closeAudio(audio);if(loaded){saveCore();unloadCore();}bitmap.recycle();}
    }
    @Override protected void onResume(){super.onResume();foreground=true;immersive();}
    @Override protected void onPause(){foreground=false;clearKeys();super.onPause();}
    @Override protected void onDestroy(){try{stopWorker();}catch(Exception ignored){}super.onDestroy();}
    @Override public void onBackPressed(){if(romUri!=null){try{stopWorker();}catch(Exception ignored){return;}romUri=null;showHome();}else super.onBackPressed();}
    private int key(int code){
        switch(code){
            case KeyEvent.KEYCODE_DPAD_UP:case KeyEvent.KEYCODE_W:return UP;
            case KeyEvent.KEYCODE_DPAD_DOWN:case KeyEvent.KEYCODE_S:return DOWN;
            case KeyEvent.KEYCODE_DPAD_LEFT:case KeyEvent.KEYCODE_A:return LEFT;
            case KeyEvent.KEYCODE_DPAD_RIGHT:case KeyEvent.KEYCODE_D:return RIGHT;
            case KeyEvent.KEYCODE_K:case KeyEvent.KEYCODE_BUTTON_A:return A;
            case KeyEvent.KEYCODE_L:case KeyEvent.KEYCODE_BUTTON_B:return B;
            case KeyEvent.KEYCODE_U:case KeyEvent.KEYCODE_BUTTON_L1:return L;
            case KeyEvent.KEYCODE_O:case KeyEvent.KEYCODE_BUTTON_R1:return R;
            case KeyEvent.KEYCODE_H:case KeyEvent.KEYCODE_BUTTON_SELECT:return SELECT;
            case KeyEvent.KEYCODE_ENTER:case KeyEvent.KEYCODE_BUTTON_START:return START;
        }return 0;
    }
    @Override public boolean onKeyDown(int code,KeyEvent e){int b=key(code);if(b!=0&&romUri!=null){keyMask|=b;return true;}return super.onKeyDown(code,e);}
    @Override public boolean onKeyUp(int code,KeyEvent e){int b=key(code);if(b!=0&&romUri!=null){keyMask&=~b;return true;}return super.onKeyUp(code,e);}

    private class Pad extends View {
        final boolean left;final Paint p=new Paint(Paint.ANTI_ALIAS_FLAG);float w,h,s,cx,cy,unit,rad;
        Pad(boolean l){super(MainActivity.this);left=l;setFocusable(false);setContentDescription(l?"Direcional, L, Select, Start":"R, A, B");}
        @Override protected void onSizeChanged(int a,int b,int c,int d){w=a;h=b;s=Math.min(w,h*.6f);cx=w/2;cy=h*.48f;unit=s*.25f;rad=s*.20f;}
        private int current(){return left?leftMask:rightMask;}
        private void stroke(){p.setStyle(Paint.Style.STROKE);p.setStrokeWidth(Math.max(1,s*.012f));p.setColor(OUT);}
        private void fill(int color){p.setStyle(Paint.Style.FILL);p.setColor(color);}
        private void txt(Canvas c,String label,float x,float y,float size,int color){fill(color);p.setTextAlign(Paint.Align.CENTER);p.setTypeface(Typeface.create("sans-serif",Typeface.NORMAL));p.setTextSize(size);c.drawText(label,x,y-(p.ascent()+p.descent())/2,p);}
        private void pill(Canvas c,String text,float x,float y,float width,int bit){RectF b=new RectF(x-width/2,y-s*.10f,x+width/2,y+s*.10f);boolean down=(current()&bit)!=0;fill(down?IN:Color.BLACK);c.drawRoundRect(b,s*.1f,s*.1f,p);stroke();c.drawRoundRect(b,s*.1f,s*.1f,p);txt(c,text,x,y,s*.12f,down?Color.BLACK:IN);}
        private void circle(Canvas c,String text,float x,float y,int bit){boolean down=(current()&bit)!=0;fill(down?IN:Color.BLACK);c.drawCircle(x,y,rad,p);stroke();c.drawCircle(x,y,rad,p);txt(c,text,x,y,s*.19f,down?Color.BLACK:IN);}
        private void arm(Canvas c,float x,float y,int bit,String arrow){if((current()&bit)!=0){fill(0x55FFFFFF);c.drawRect(x-unit*.49f,y-unit*.49f,x+unit*.49f,y+unit*.49f,p);}txt(c,arrow,x,y,s*.17f,IN);}
        @Override protected void onDraw(Canvas c){
            super.onDraw(c);if(s<=0)return;
            if(left){
                float u=unit/2;Path q=new Path();q.moveTo(cx-u,cy-3*u);q.lineTo(cx+u,cy-3*u);q.lineTo(cx+u,cy-u);q.lineTo(cx+3*u,cy-u);q.lineTo(cx+3*u,cy+u);q.lineTo(cx+u,cy+u);q.lineTo(cx+u,cy+3*u);q.lineTo(cx-u,cy+3*u);q.lineTo(cx-u,cy+u);q.lineTo(cx-3*u,cy+u);q.lineTo(cx-3*u,cy-u);q.lineTo(cx-u,cy-u);q.close();stroke();c.drawPath(q,p);
                arm(c,cx,cy-unit,UP,"▲");arm(c,cx,cy+unit,DOWN,"▼");arm(c,cx-unit,cy,LEFT,"◀");arm(c,cx+unit,cy,RIGHT,"▶");
                pill(c,"L",cx,h*.15f,s*.58f,L);pill(c,"SELECT",w*.27f,h*.85f,s*.45f,SELECT);pill(c,"START",w*.74f,h*.85f,s*.45f,START);
            }else{pill(c,"R",cx,h*.15f,s*.58f,R);circle(c,"B",w*.73f,h*.43f,B);circle(c,"A",w*.39f,h*.67f,A);}
        }
        private boolean hit(float x,float y,float bx,float by,float hw,float hh){return Math.abs(x-bx)<=hw&&Math.abs(y-by)<=hh;}
        private int at(float x,float y){
            if(left){
                if(hit(x,y,cx,h*.15f,s*.37f,s*.15f))return L;
                if(hit(x,y,w*.27f,h*.85f,s*.26f,s*.15f))return SELECT;
                if(hit(x,y,w*.74f,h*.85f,s*.26f,s*.15f))return START;
                float dx=x-cx,dy=y-cy;int m=0;
                if(Math.abs(dx)<unit*1.9f&&Math.abs(dy)<unit*1.9f){if(dx>unit*.40f)m|=RIGHT;if(dx<-unit*.40f)m|=LEFT;if(dy>unit*.40f)m|=DOWN;if(dy<-unit*.40f)m|=UP;}return m;
            }
            if(hit(x,y,cx,h*.15f,s*.37f,s*.15f))return R;
            int m=0;if(Math.hypot(x-w*.73f,y-h*.43f)<rad*1.2f)m|=B;if(Math.hypot(x-w*.39f,y-h*.67f)<rad*1.2f)m|=A;return m;
        }
        @Override public boolean onTouchEvent(android.view.MotionEvent e){
            int action=e.getActionMasked(),mask=0;
            if(action!=MotionEvent.ACTION_CANCEL&&action!=MotionEvent.ACTION_UP){for(int i=0;i<e.getPointerCount();i++){if(action==MotionEvent.ACTION_POINTER_UP&&i==e.getActionIndex())continue;mask|=at(e.getX(i),e.getY(i));}}
            if(left)leftMask=mask;else rightMask=mask;invalidate();return true;
        }
    }
}
