package
{
   import Interfaces.AlertBox;
   import Interfaces.Load;
   import Interfaces.TitleLoad;
   import MapEvents.*;
   import Maps.Area1.*;
   import Weapons.Hands.Fists;
   import com.greensock.TweenMax;
   import com.greensock.easing.*;
   import flash.display.Bitmap;
   import flash.display.Loader;
   import flash.display.MovieClip;
   import flash.display.StageQuality;
   import flash.events.Event;
   import flash.events.IOErrorEvent;
   import flash.events.KeyboardEvent;
   import flash.events.MouseEvent;
   import flash.external.ExternalInterface;
   import flash.geom.ColorTransform;
   import flash.net.SharedObject;
   import flash.net.URLRequest;
   import flash.utils.getDefinitionByName;
   
   public class TitleScreen
   {
      
      public static var MC:MovieClip;
      
      public static var likwidLogo:MovieClip;
      
      public static var sponsorLogo:MovieClip;
      
      public static var nameCharMC:MovieClip;
      
      public static var titleButtons:MovieClip;
      
      public static var pauseOverlay:MovieClip;
      
      public static var premiumMC:MovieClip;
      
      public static var AGILoginMC:MovieClip;
      
      public static var titleGlobalSaveMC:MovieClip;
      
      private static const CORNER_MARGIN:Number = 16;
      
      private static const BTN_ROW_Y:Number = 435;
      
      private static const BTN_GAP:Number = 26;
      
      private static const BTN_HIT_INSET_X:Number = 4;
      
      private static const BTN_HIT_INSET_Y:Number = 2;
      
      private static const EDGE_TEXT_MARGIN:Number = 14;
      
      private static const DISCORD_BUTTON_SIZE:Number = 26;
      
      public function TitleScreen()
      {
         super();
      }
      
      public static function init() : *
      {
         Main.stageRef.quality = StageQuality.HIGH;
         MC = new titleScreenBG();
         Main.MC.addChild(MC);
         MC.x = Math.round((Main.stageRef.stageWidth - 720) / 2);
         addLikwidLogo();
         MC.versionTxt.text = "v " + Main.versionNum;
         positionCornerText();
         if(Sounds.curMusic != Sounds.musicTitle)
         {
            Sounds.fadeMusic(Sounds.musicTitle,true,100,2);
         }
         addBuypremiumMC();
         titleButtons = new MovieClip();
         MC.addChild(titleButtons);
         addGlobalSaveTxt();
         AGILoginMC = new MovieClip();
         MC.addChild(AGILoginMC);
         AGI.agi.showLoginStatus(280,10,null,TitleScreen.AGILoginMC);
         TweenMax.to(MC,0,{"colorTransform":{
            "tint":16777215,
            "tintAmount":1
         }});
         TweenMax.to(MC,3,{
            "colorTransform":{
               "tint":16777215,
               "tintAmount":0
            },
            "easing":Strong.easeIn
         });
         addButtons();
         addDiscordButton();
         addXButton();
         AGI.agi.initAGUI({"onLogin":AGI.AGILogIn});
         if(AGI.agi.isLoggedIn())
         {
            removeGlobalSaveTxt();
         }
         if(ExternalInterface.available)
         {
            try
            {
               if(ExternalInterface.call("castawayAutoLoad") == true)
               {
                  TweenMax.delayedCall(2.5,TitleScreen.autoLoadSave);
               }
            }
            catch(e:Error)
            {
            }
         }
      }
      
      private static function autoLoadSave() : *
      {
         var _loc1_:SharedObject = SharedObject.getLocal("c2SaveAuto");
         if(_loc1_ != null && _loc1_.data != null)
         {
            Load.loadGame(_loc1_.data,_loc1_);
         }
      }
      
      private static function addGlobalSaveTxt() : *
      {
      }
      
      public static function removeGlobalSaveTxt() : *
      {
         if(MC != null && MC.contains(titleGlobalSaveMC))
         {
            MC.removeChild(titleGlobalSaveMC);
         }
      }
      
      private static function positionCornerText() : *
      {
         var _loc1_:* = MC.getChildAt(1);
         _loc1_.x = EDGE_TEXT_MARGIN - MC.x;
         MC.versionTxt.x = Main.stageRef.stageWidth - EDGE_TEXT_MARGIN - MC.versionTxt.width - MC.x;
      }
      
      private static function addLikwidLogo() : *
      {
         likwidLogo = new titleLogoLikwid();
         MC.addChild(likwidLogo);
         likwidLogo.x = CORNER_MARGIN + likwidLogo.width / 2 - MC.x;
         likwidLogo.y = CORNER_MARGIN + likwidLogo.height / 2;
         likwidLogo.addEventListener(MouseEvent.ROLL_OVER,growBtn,false,0,true);
         likwidLogo.addEventListener(MouseEvent.ROLL_OUT,shrinkBtn,false,0,true);
         likwidLogo.addEventListener(MouseEvent.MOUSE_DOWN,Global.likwidSite,false,0,true);
         likwidLogo.addEventListener(MouseEvent.MOUSE_UP,Global.buttonClickSound,false,0,true);
         likwidLogo.buttonMode = true;
         likwidLogo.useHandCursor = true;
      }
      
      private static function addSponsorLogo() : *
      {
      }
      
      private static function growBtn(param1:MouseEvent) : *
      {
         new TweenMax(param1.target,0.1,{
            "scaleX":1.05,
            "scaleY":1.05,
            "easing":Bounce.easeIn
         });
      }
      
      private static function shrinkBtn(param1:MouseEvent) : *
      {
         new TweenMax(param1.target,0.1,{
            "scaleX":1,
            "scaleY":1,
            "easing":Bounce.easeIn
         });
      }
      
      private static function addButtons() : *
      {
         var _loc6_:Class = null;
         var _loc7_:* = undefined;
         var _loc9_:MovieClip = null;
         var _loc1_:Array = new Array(["titleBtnNew",newGameClicked,true],["titleBtnPremium",newGamePlusClicked,anySaveCompleted()],["titleBtnContinue",continueClicked,true]);
         if(ExternalInterface.available)
         {
            _loc1_.push(["titleBtnMore",quitFromTitle,true]);
         }
         var _loc2_:Array = [];
         var _loc3_:Number = 0;
         var _loc4_:uint = 0;
         while(_loc4_ < _loc1_.length)
         {
            _loc6_ = getDefinitionByName(_loc1_[_loc4_][0]) as Class;
            _loc7_ = new _loc6_();
            titleButtons.addChild(_loc7_);
            _loc2_.push(_loc7_);
            _loc3_ += _loc7_.width;
            _loc4_++;
         }
         _loc3_ += BTN_GAP * (_loc1_.length - 1);
         var _loc5_:Number = Math.round(360 - _loc3_ / 2);
         _loc4_ = 0;
         while(_loc4_ < _loc2_.length)
         {
            _loc7_ = _loc2_[_loc4_];
            _loc7_.x = _loc5_;
            _loc7_.y = BTN_ROW_Y;
            _loc5_ += _loc7_.width + BTN_GAP;
            _loc9_ = new MovieClip();
            _loc9_.graphics.beginFill(0,1);
            _loc9_.graphics.drawRect(BTN_HIT_INSET_X,BTN_HIT_INSET_Y,_loc7_.width - 2 * BTN_HIT_INSET_X,_loc7_.height - 2 * BTN_HIT_INSET_Y);
            _loc9_.graphics.endFill();
            _loc7_.addChild(_loc9_);
            _loc9_.visible = false;
            _loc7_.hitArea = _loc9_;
            _loc7_.mouseChildren = false;
            if(_loc1_[_loc4_][2] == true)
            {
               if(_loc7_ is titleBtnPremium)
               {
                  _loc7_.addEventListener(MouseEvent.ROLL_OVER,ngPlusRollOver,false,0,true);
                  _loc7_.addEventListener(MouseEvent.ROLL_OUT,ngPlusRollOut,false,0,true);
               }
               else
               {
                  _loc7_.addEventListener(MouseEvent.ROLL_OVER,Global.btnRollOver,false,0,true);
                  _loc7_.addEventListener(MouseEvent.ROLL_OUT,Global.btnRollOut,false,0,true);
               }
               _loc7_.addEventListener(MouseEvent.MOUSE_UP,_loc1_[_loc4_][1],false,0,true);
               _loc7_.addEventListener(MouseEvent.MOUSE_UP,Global.buttonClickSound,false,0,true);
               if(_loc4_ == 2)
               {
                  Main.cellanNavSelection = _loc7_;
                  _loc7_.dispatchEvent(new MouseEvent(MouseEvent.ROLL_OVER,false));
               }
            }
            else
            {
               _loc7_.mouseEnabled = false;
               _loc7_.alpha = 0.4;
            }
            _loc4_++;
         }
      }
      
      private static function ngPlusRollOver(param1:MouseEvent) : void
      {
         param1.currentTarget.gotoAndStop(1);
         param1.currentTarget.transform.colorTransform = new ColorTransform(1,1,1,1,0,128,140,0);
      }
      
      private static function ngPlusRollOut(param1:MouseEvent) : void
      {
         param1.currentTarget.gotoAndStop(1);
         param1.currentTarget.transform.colorTransform = new ColorTransform();
      }
      
      private static function addDiscordButton() : void
      {
         if(!ExternalInterface.available)
         {
            return;
         }
         var button:MovieClip = new MovieClip();
         button.name = "discordButton";
         button.x = Main.stageRef.stageWidth - 82 - MC.x;
         button.y = Main.stageRef.stageHeight - 6 - DISCORD_BUTTON_SIZE;
         button.graphics.beginFill(5793266);
         button.graphics.drawRect(0,0,DISCORD_BUTTON_SIZE,DISCORD_BUTTON_SIZE);
         button.graphics.endFill();
         button.alpha = 0.9;
         button.buttonMode = true;
         button.mouseChildren = false;
         var logo:Loader = new Loader();
         logo.contentLoaderInfo.addEventListener(Event.COMPLETE,discordLogoLoaded,false,0,true);
         logo.contentLoaderInfo.addEventListener(IOErrorEvent.IO_ERROR,discordLogoFailed,false,0,true);
         button.addChild(logo);
         logo.load(new URLRequest("discord-button.png"));
         button.addEventListener(MouseEvent.ROLL_OVER,discordRollOver,false,0,true);
         button.addEventListener(MouseEvent.ROLL_OUT,discordRollOut,false,0,true);
         button.addEventListener(MouseEvent.CLICK,openDiscord,false,0,true);
         button.addEventListener(MouseEvent.CLICK,Global.buttonClickSound,false,0,true);
         MC.addChild(button);
      }
      
      private static function addXButton() : void
      {
         if(!ExternalInterface.available)
         {
            return;
         }
         var button:MovieClip = new MovieClip();
         button.name = "xButton";
         button.x = Main.stageRef.stageWidth - 114 - MC.x;
         button.y = Main.stageRef.stageHeight - 6 - DISCORD_BUTTON_SIZE;
         button.graphics.beginFill(16777215,0);
         button.graphics.drawRect(0,0,DISCORD_BUTTON_SIZE,DISCORD_BUTTON_SIZE);
         button.graphics.endFill();
         button.alpha = 0.9;
         button.buttonMode = true;
         button.mouseChildren = false;
         var logo:Loader = new Loader();
         logo.contentLoaderInfo.addEventListener(Event.COMPLETE,discordLogoLoaded,false,0,true);
         logo.contentLoaderInfo.addEventListener(IOErrorEvent.IO_ERROR,discordLogoFailed,false,0,true);
         button.addChild(logo);
         logo.load(new URLRequest("x-button.png"));
         button.addEventListener(MouseEvent.ROLL_OVER,discordRollOver,false,0,true);
         button.addEventListener(MouseEvent.ROLL_OUT,discordRollOut,false,0,true);
         button.addEventListener(MouseEvent.CLICK,openX,false,0,true);
         button.addEventListener(MouseEvent.CLICK,Global.buttonClickSound,false,0,true);
         MC.addChild(button);
      }
      
      private static function discordLogoLoaded(event:Event) : void
      {
         var logo:Loader = event.currentTarget.loader;
         if(logo.content is Bitmap)
         {
            Bitmap(logo.content).smoothing = true;
         }
         logo.width = DISCORD_BUTTON_SIZE;
         logo.height = DISCORD_BUTTON_SIZE;
      }
      
      private static function discordLogoFailed(event:IOErrorEvent) : void
      {
      }
      
      private static function discordRollOver(event:MouseEvent) : void
      {
         event.currentTarget.alpha = 1;
      }
      
      private static function discordRollOut(event:MouseEvent) : void
      {
         event.currentTarget.alpha = 0.9;
      }
      
      private static function openDiscord(event:MouseEvent) : void
      {
         try
         {
            ExternalInterface.call("steamOpenDiscord");
         }
         catch(e:Error)
         {
         }
      }
      
      private static function openX(event:MouseEvent) : void
      {
         try
         {
            ExternalInterface.call("steamOpenX");
         }
         catch(e:Error)
         {
         }
      }
      
      private static function quitFromTitle(param1:MouseEvent = null) : *
      {
         if(ExternalInterface.available)
         {
            try
            {
               ExternalInterface.call("steamQuit");
            }
            catch(e:Error)
            {
            }
         }
      }
      
      public static function addPauseOverlay() : *
      {
         pauseOverlay = Global.fullScreenOverlay(nightOverlay);
         MC.addChild(pauseOverlay);
         pauseOverlay.x = -MC.x;
         pauseOverlay.alpha = 0.5;
      }
      
      public static function removePauseOverlay() : *
      {
         if(MC != null && pauseOverlay != null && MC.contains(pauseOverlay))
         {
            MC.removeChild(pauseOverlay);
         }
         pauseOverlay = null;
      }
      
      public static function addBuypremiumMC() : *
      {
         addPremiumTitle();
      }
      
      private static function checkLoggedIn(param1:MouseEvent = null) : *
      {
         AGI.agi.showLogin(AGI.purchaseLogIn);
      }
      
      public static function addPremiumTitle() : *
      {
         if(premiumMC != null && MC.contains(premiumMC))
         {
            MC.removeChild(premiumMC);
         }
         premiumMC = null;
      }
      
      public static function newGameClicked(param1:MouseEvent = null) : *
      {
         var _loc2_:SharedObject = SharedObject.getLocal("c2SaveAuto");
         if(_loc2_ != null && _loc2_.data != null && _loc2_.data.heroInfo != null)
         {
            AlertBox.addAlert(Main.MC,250,"Starting a new game will replace your most recent\nAuto-Save once you begin playing. Your manual save\nslots are not affected.\n\nStart a new game?",newGameConfirmed,[true],false,true);
         }
         else
         {
            nameCharacter();
         }
      }
      
      public static function newGameConfirmed(param1:MouseEvent = null) : *
      {
         AlertBox.removeAlert();
         nameCharacter();
      }
      
      private static function continueClicked(param1:MouseEvent = null) : *
      {
         TitleLoad.ngPlusMode = false;
         TitleLoad.showInterface();
      }
      
      private static function newGamePlusClicked(param1:MouseEvent = null) : *
      {
         TitleLoad.ngPlusMode = true;
         TitleLoad.showInterface();
      }
      
      public static function anySaveCompleted() : Boolean
      {
         return saveSlotCompleted("c2SaveAuto") || saveSlotCompleted("c2Save0") || saveSlotCompleted("c2Save1") || saveSlotCompleted("c2Save2");
      }
      
      public static function saveSlotCompleted(param1:String) : Boolean
      {
         var _loc2_:SharedObject = SharedObject.getLocal(param1);
         if(_loc2_ == null || _loc2_.data == null || _loc2_.data.heroInfo == null)
         {
            return false;
         }
         if(_loc2_.data.heroInfo.gameCompleted == null)
         {
            return false;
         }
         return _loc2_.data.heroInfo.gameCompleted[0] == true;
      }
      
      public static function nameCharacter(param1:MouseEvent = null) : *
      {
         addPauseOverlay();
         nameCharMC = new intTitleNameCharBG();
         MC.addChild(nameCharMC);
         nameCharMC.x = 200;
         nameCharMC.y = 170;
         nameCharMC.txtHeroName.restrict = "a-zA-Z0-9 ";
         Main.stageRef.focus = nameCharMC.txtHeroName;
         addNameButtons();
         Main.stageRef.addEventListener(KeyboardEvent.KEY_DOWN,nameKeyDown);
      }
      
      private static function nameKeyDown(param1:KeyboardEvent) : void
      {
         if(param1.keyCode == 13)
         {
            checkName();
         }
         else if(param1.keyCode == 27)
         {
            closeNameInt();
         }
      }
      
      private static function addNameButtons() : *
      {
         var _loc3_:* = undefined;
         var _loc1_:* = new Array(["Cancel",closeNameInt],["Confirm",checkName]);
         var _loc2_:uint = 0;
         while(_loc2_ < _loc1_.length)
         {
            _loc3_ = new intGameBtn();
            nameCharMC.addChild(_loc3_);
            _loc3_.btnName.text = _loc1_[_loc2_][0];
            _loc3_.x = _loc2_ * 130 + 85;
            _loc3_.y = 108;
            _loc3_.num = _loc2_;
            _loc3_.mouseChildren = false;
            _loc3_.addEventListener(MouseEvent.ROLL_OVER,Global.btnRollOver,false,0,true);
            _loc3_.addEventListener(MouseEvent.ROLL_OUT,Global.btnRollOut,false,0,true);
            _loc3_.addEventListener(MouseEvent.MOUSE_UP,_loc1_[_loc2_][1],false,0,true);
            _loc3_.addEventListener(MouseEvent.MOUSE_UP,Global.buttonClickSound,false,0,true);
            _loc2_++;
         }
      }
      
      private static function checkName(param1:MouseEvent = null) : *
      {
         var _loc2_:String = nameCharMC.txtHeroName.text;
         if(_loc2_.length < 3 || _loc2_ == "")
         {
            AlertBox.addAlert(MC,260,"Your name must be at least 3 characters.",AlertBox.removeAlert);
         }
         else if(checkAllSpaces(_loc2_))
         {
            AlertBox.addAlert(MC,260,"This name cannot contain all spaces.",AlertBox.removeAlert);
         }
         else
         {
            HeroInfo.charName = _loc2_;
            confirmName();
         }
      }
      
      private static function checkAllSpaces(param1:String) : Boolean
      {
         var _loc2_:Boolean = true;
         var _loc3_:uint = 0;
         while(_loc3_ < param1.length)
         {
            if(param1.charAt(_loc3_) != " ")
            {
               _loc2_ = false;
            }
            _loc3_++;
         }
         if(_loc2_)
         {
            return true;
         }
         return false;
      }
      
      private static function confirmName() : *
      {
         Main.stageRef.removeEventListener(KeyboardEvent.KEY_DOWN,nameKeyDown);
         resetHeroStats();
         if(Eggs.eggCheckTimer != null)
         {
            Eggs.eggCheckTimer.kill();
         }
         if(Time.globalTimer != null)
         {
            Time.globalTimer.kill();
         }
         Eggs.eggCheckTimer = new TweenMax(Main.stageRef,60,{
            "repeat":-1,
            "onComplete":Eggs.checkEggs,
            "onRepeat":Eggs.checkEggs
         });
         Time.globalTimer = new TweenMax(Main.stageRef,Time.timeInterval,{
            "repeat":-1,
            "onComplete":Time.startTimer,
            "onRepeat":Time.startTimer
         });
         MC.removeChild(nameCharMC);
         Sounds.fadeMusic(Sounds.musicTitle,false,0,2);
         TweenMax.to(MC,3,{
            "colorTransform":{
               "tint":16777215,
               "tintAmount":1
            },
            "onCompleteDelay":1,
            "easing":Strong.easeIn,
            "onComplete":beginGame
         });
      }
      
      public static function applyNGPlusReset() : *
      {
         HeroInfo.ngPlusLevel += 1;
         HeroInfo.curQuests = new Array();
         HeroInfo.completedQuests = new Array();
         HeroInfo.teleportAreas = new Array();
         HeroInfo.gatesUnlocked = new Array();
         HeroInfo.bossesKilled = new Array();
         HeroInfo.itemsCrafted = new Array();
         HeroInfo.mapItems = new Array();
         HeroInfo.statuesUnlocked = new Array();
         HeroInfo.IntroMap1 = false;
         HeroInfo.IntroMap2 = false;
         HeroInfo.IntroMap2Stick = false;
         HeroInfo.IntroMap2Equip = false;
         HeroInfo.IntroMap3 = false;
         HeroInfo.IntroMap4 = false;
         HeroInfo.IntroMap5 = false;
         HeroInfo.IntroMap5FirstOre = false;
         HeroInfo.IntroMap5SigilSpeech = false;
         HeroInfo.IntroMap5SigilQuests = false;
         HeroInfo.IntroMap5SigilBossQuest = false;
         HeroInfo.IntroStable = false;
         HeroInfo.IntroPetRes = false;
         HeroInfo.IntroTeleport = false;
         HeroInfo.IntroMeanie = false;
         HeroInfo.IntroTown = false;
         HeroInfo.IntroArea2Map5 = false;
         HeroInfo.IntroTalisman = false;
         HeroInfo.endGameSpeech = false;
         HeroInfo.hasBloodOfCrius = false;
         HeroInfo.hasBloodOfOceanus = false;
         HeroInfo.hasBloodOfCronus = false;
         HeroInfo.hasBloodOfIapetus = false;
         HeroInfo.hasBloodOfGaea = false;
         HeroInfo.hasBloodOfCoeus = false;
         HeroInfo.hasBloodOfHyperion = false;
      }
      
      private static function resetHeroStats() : *
      {
         HeroInfo.cellanCosmetics = {};
         HeroInfo.lvl = 1;
         HeroInfo.EXP = 0;
         HeroInfo.STR = 6;
         HeroInfo.weapSTR = 0;
         HeroInfo.DEF = 5;
         HeroInfo.AGI = 6;
         HeroInfo.MAG = 5;
         HeroInfo.upgradePoints = 0;
         HeroInfo.skillPoints = 0;
         HeroInfo.gold = 0;
         HeroInfo.MP = Character.getMaxMPAmt(HeroInfo.MAG);
         HeroInfo.HP = Character.getMaxHPAmt(HeroInfo.DEF);
         HeroInfo.inventoryEquipment = new Array();
         HeroInfo.inventoryItems = new Array();
         HeroInfo.inventoryMaterials = new Array();
         HeroInfo.petBloodNum = 0;
         HeroInfo.quickSlots = new Array();
         HeroInfo.weapon = Fists;
         HeroInfo.armorHelmet = null;
         HeroInfo.armorTorso = null;
         HeroInfo.armorArms = null;
         HeroInfo.armorLegs = null;
         HeroInfo.shield = null;
         HeroInfo.accessory = new Array();
         HeroInfo.atksAttacks = new Array();
         HeroInfo.atksMagic = new Array();
         HeroInfo.skillQuickSlots = new Array();
         HeroInfo.curQuests = new Array();
         HeroInfo.completedQuests = new Array();
         HeroInfo.teleportAreas = new Array();
         HeroInfo.gatesUnlocked = new Array();
         HeroInfo.bossesKilled = new Array();
         HeroInfo.itemsCrafted = new Array();
         PetInfo.petArr = new Array();
         PetInfo.deadPets = new Array();
         PetInfo.temperment = "assist";
         Eggs.invEggs = new Array();
         Eggs.eggArr = new Array();
         HeroInfo.IntroMap1 = false;
         HeroInfo.IntroMap2 = false;
         HeroInfo.IntroMap2Stick = false;
         HeroInfo.IntroMap2Equip = false;
         HeroInfo.IntroMap3 = false;
         HeroInfo.tutEgg = false;
         HeroInfo.tutLevelUp = false;
         HeroInfo.IntroMap4 = false;
         HeroInfo.tutPetDeath = false;
         HeroInfo.IntroMap5 = false;
         HeroInfo.IntroMap5FirstOre = false;
         HeroInfo.IntroMap5SigilSpeech = false;
         HeroInfo.IntroMap5SigilQuests = false;
         HeroInfo.IntroMap5SigilBossQuest = false;
         HeroInfo.IntroStable = false;
         HeroInfo.IntroPetRes = false;
         HeroInfo.IntroTeleport = false;
         HeroInfo.IntroMeanie = false;
         HeroInfo.IntroTown = false;
         HeroInfo.IntroArea2Map5 = false;
         HeroInfo.endGameSpeech = false;
         HeroInfo.IntroTalisman = false;
         HeroInfo.hasBloodOfCrius = false;
         HeroInfo.hasBloodOfOceanus = false;
         HeroInfo.hasBloodOfCronus = false;
         HeroInfo.hasBloodOfIapetus = false;
         HeroInfo.hasBloodOfGaea = false;
         HeroInfo.hasBloodOfCoeus = false;
         HeroInfo.hasBloodOfHyperion = false;
      }
      
      private static function beginGame() : *
      {
         Main.MC.removeChild(TitleScreen.MC);
         AGI.agi.hideLoginStatus();
         Main.stageRef.quality = StageQuality.MEDIUM;
         Eggs.eggCheckTimer = new TweenMax(Main.stageRef,60,{
            "repeat":-1,
            "onComplete":Eggs.checkEggs,
            "onRepeat":Eggs.checkEggs
         });
         Time.globalTimer = new TweenMax(Main.stageRef,Time.timeInterval,{
            "repeat":-1,
            "onComplete":Time.startTimer,
            "onRepeat":Time.startTimer
         });
         HeroInfo.addPremiumContent();
         Map.getMap(Map1,-99,-99,true);
      }
      
      private static function closeNameInt(param1:MouseEvent = null) : *
      {
         Main.stageRef.removeEventListener(KeyboardEvent.KEY_DOWN,nameKeyDown);
         removePauseOverlay();
         MC.removeChild(nameCharMC);
      }
   }
}

