package
{
   import Interfaces.AlertBox;
   import Interfaces.Inventory;
   import Interfaces.InventoryUpsell;
   import Interfaces.LoadSlotAGI;
   import Interfaces.Save;
   import Interfaces.TitleLoad;
   import com.greensock.TweenMax;
   import flash.display.MovieClip;
   import flash.events.Event;
   import flash.events.MouseEvent;
   import flash.external.ExternalInterface;
   
   public class AGI
   {
      
      public static var agi:Object;
      
      public static var modalWindow:MovieClip;
      
      public static var achievementsAPI:*;
      
      public static var agi_url:String = "http://agi.armorgames.com/assets/agi/AGI.swf";
      
      public static var devKey:String = "150fa058ac61d33029b24c5dbd7ada02";
      
      public static var gameKey:String = "castaway-2";
      
      public static var hasPrem:Boolean = false;
      
      private static var apiKey:String = "C4D2B100-84BF-40D9-B0E8-A902D0E21C5E";
      
      public function AGI()
      {
         super();
      }
      
      public static function init() : *
      {
         agi = {
            "isLoggedIn":function():Boolean
            {
               return false;
            },
            "showLoginStatus":function(a:* = null, b:* = null, c:* = null, d:* = null):void
            {
            },
            "hideLoginStatus":function():void
            {
            },
            "initAGUI":function(a:* = null):void
            {
            },
            "showLogin":function(a:* = null):void
            {
            },
            "retrieveUserData":function(a:* = null, b:* = null):Boolean
            {
               return false;
            },
            "submitUserDataObject":function(a:* = null, b:* = null):void
            {
            },
            "getUserName":function():String
            {
               return "Player";
            }
         };
      }
      
      private static function loadComplete(param1:Event) : void
      {
         agi = param1.currentTarget.content;
         Main.timelineRef.addChild(agi);
         agi.init(devKey,gameKey);
      }
      
      public static function saveGame(param1:String, param2:Object) : *
      {
         switch(param1)
         {
            case "c2SaveAuto":
               agi.submitUserDataObject({"c2SaveAuto":param2},saveCallbackAuto);
               break;
            case "c2Save0":
               Save.disableSaveSlots();
               agi.submitUserDataObject({"c2Save0":param2},saveCallback);
               break;
            case "c2Save1":
               Save.disableSaveSlots();
               agi.submitUserDataObject({"c2Save1":param2},saveCallback);
               break;
            case "c2Save2":
               Save.disableSaveSlots();
               agi.submitUserDataObject({"c2Save2":param2},saveCallback);
         }
      }
      
      public static function saveCallback(param1:Object) : void
      {
         var _loc2_:* = undefined;
         if(param1.success)
         {
            _loc2_ = new intAutoSaveTxt();
            Interface.MC.addChild(_loc2_);
            _loc2_.saveTxt.text = "- Game Saved -";
            _loc2_.y = 12;
            _loc2_.x = (Main.stageRef.stageWidth - 720) / 2;
            _loc2_.alpha = 0;
            new TweenMax(_loc2_,0.5,{
               "alpha":1,
               "yoyo":true,
               "repeat":1,
               "repeatDelay":0.5,
               "onComplete":Game.removeAutoSave,
               "onCompleteParams":[_loc2_]
            });
            Save.endSave();
         }
         else
         {
            AlertBox.addAlert(Interface.MC,250,"AG Global Save Error: " + param1.error,null,null,true);
         }
      }
      
      public static function saveCallbackAuto(param1:Object) : void
      {
         var _loc2_:* = undefined;
         if(param1.success)
         {
            _loc2_ = new intAutoSaveTxt();
            Interface.MC.addChild(_loc2_);
            _loc2_.saveTxt.text = "- Game Saved -";
            _loc2_.y = 12;
            _loc2_.x = (Main.stageRef.stageWidth - 720) / 2;
            _loc2_.alpha = 0;
            new TweenMax(_loc2_,0.5,{
               "alpha":1,
               "yoyo":true,
               "repeat":1,
               "repeatDelay":0.5,
               "onComplete":Game.removeAutoSave,
               "onCompleteParams":[_loc2_]
            });
         }
         else
         {
            AlertBox.addAlert(Interface.MC,250,"AG Global Save Error: " + param1.error,null,null,true);
         }
      }
      
      public static function getSaveCallback(param1:Object) : *
      {
         var _loc2_:Object = null;
         if(param1.success)
         {
            _loc2_ = param1.data;
            TitleLoad.saveAuto.getSaveCallback(_loc2_.c2SaveAuto);
            TitleLoad.save0.getSaveCallback(_loc2_.c2Save0);
            TitleLoad.save1.getSaveCallback(_loc2_.c2Save1);
            TitleLoad.save2.getSaveCallback(_loc2_.c2Save2);
         }
         else
         {
            AlertBox.addAlert(Main.MC,250,"Unable to retrieve AG Global saves. Are you connected to the internet?: " + param1.error,null,null,true);
         }
      }
      
      public static function getSaveCallbackInn(param1:Object) : *
      {
         var _loc2_:Object = null;
         if(param1.success)
         {
            _loc2_ = param1.data;
            Save.save0.getSaveCallback(_loc2_.c2Save0);
            Save.save1.getSaveCallback(_loc2_.c2Save1);
            Save.save2.getSaveCallback(_loc2_.c2Save2);
         }
         else
         {
            AlertBox.addAlert(Interface.MC,250,"Global Save Error: " + param1.error,null);
         }
      }
      
      public static function doesSaveExist(param1:String) : Boolean
      {
         return agi.retrieveUserData(checkForSave,param1);
      }
      
      public static function checkForSave(param1:Object) : Boolean
      {
         var _loc3_:Object = null;
         var _loc2_:Boolean = false;
         if(param1.success)
         {
            _loc3_ = param1.data;
            if(_loc3_ == null)
            {
               _loc2_ = false;
            }
            else
            {
               new LoadSlotAGI(0,true);
               _loc2_ = true;
            }
         }
         return _loc2_;
      }
      
      public static function AGILogIn(param1:Object) : void
      {
         if(param1.success)
         {
            if(param1.loggedIn)
            {
               if(TitleScreen.MC != null && Main.MC.contains(TitleScreen.MC))
               {
                  TitleScreen.removeGlobalSaveTxt();
               }
               if(checkForPurchase() == true)
               {
               }
            }
            else
            {
               disablePremium();
            }
         }
      }
      
      public static function purchaseLogIn(param1:Object) : void
      {
         if(param1.success)
         {
            if(param1.loggedIn)
            {
               if(TitleScreen.MC != null && Main.MC.contains(TitleScreen.MC))
               {
                  TitleScreen.addPremiumTitle();
               }
               else if(Inventory.MC != null && Interface.MC != null && Interface.MC.contains(Inventory.MC))
               {
                  Main.MC.removeChild(InventoryUpsell.MC);
                  if(HeroInfo.hasPremiumItems == false)
                  {
                     AGI.hasPrem = true;
                     HeroInfo.addPremiumContent();
                     Inventory.curCategory = 0;
                     Inventory.showInterface();
                  }
               }
            }
            else
            {
               disablePremium();
            }
         }
      }
      
      public static function purchaseLogInCheckPurchase() : *
      {
         agi.retrieveUserData(purchaseLogInCheckPurchaseCallback,"PremPack1_Enabled");
      }
      
      public static function purchaseLogInCheckPurchaseCallback(param1:Object) : *
      {
         if(param1.success)
         {
            switch(param1.data)
            {
               case 2:
                  if(TitleScreen.MC != null && Main.MC.contains(TitleScreen.MC))
                  {
                     TitleScreen.addPremiumTitle();
                     break;
                  }
                  if(Inventory.MC != null && Interface.MC != null && Interface.MC.contains(Inventory.MC))
                  {
                     Main.MC.removeChild(InventoryUpsell.MC);
                     if(HeroInfo.hasPremiumItems == false)
                     {
                        AGI.hasPrem = true;
                        HeroInfo.addPremiumContent();
                        Inventory.curCategory = 0;
                        Inventory.showInterface();
                     }
                  }
                  break;
               case 1:
                  openPurchasePage();
                  break;
               case 0:
                  openPurchasePage();
                  break;
               case null:
                  openPurchasePage();
            }
         }
         else
         {
            openPurchasePage();
         }
      }
      
      public static function titleCheckPurchase() : *
      {
         agi.retrieveUserData(titleCheckPurchaseCallback,"PremPack1_Enabled");
      }
      
      public static function titleCheckPurchaseCallback(param1:Object) : *
      {
         if(param1.success)
         {
            switch(param1.data)
            {
               case 2:
                  if(TitleScreen.MC != null && Main.MC.contains(TitleScreen.MC))
                  {
                     TitleScreen.addPremiumTitle();
                  }
                  break;
               case 1:
               case 0:
               case null:
            }
         }
      }
      
      public static function checkForPurchase() : Boolean
      {
         return agi.retrieveUserData(checkForPurchaseCallback,"PremPack1_Enabled");
      }
      
      public static function checkForPurchaseCallback(param1:Object) : Boolean
      {
         var _loc2_:Boolean = false;
         if(param1.success)
         {
            switch(param1.data)
            {
               case 2:
                  hasPrem = true;
                  if(TitleScreen.MC != null && Main.MC.contains(TitleScreen.MC))
                  {
                     TitleScreen.addPremiumTitle();
                     AGI.agi.showLoginStatus(280,10,null,TitleScreen.AGILoginMC);
                  }
                  _loc2_ = true;
                  break;
               case 1:
               case 0:
               case null:
            }
         }
         return _loc2_;
      }
      
      public static function checkForPurchaseInGameCallback(param1:Object) : *
      {
         if(param1.success)
         {
            switch(param1.data)
            {
               case 2:
                  if(HeroInfo.hasPremiumItems == false)
                  {
                     HeroInfo.addPremiumContent();
                  }
                  break;
               case 1:
               case 0:
               case null:
                  InventoryUpsell.showInterface();
            }
         }
         else
         {
            InventoryUpsell.showInterface();
         }
      }
      
      public static function checkForPurchaseNewGame(param1:Object) : *
      {
         if(param1.success)
         {
            switch(param1.data)
            {
               case 2:
                  HeroInfo.addPremiumContent();
                  break;
               case 1:
               case 0:
               case null:
            }
         }
      }
      
      public static function disablePremium() : *
      {
         hasPrem = false;
         TitleScreen.addBuypremiumMC();
      }
      
      public static function disablePremiumCallback(param1:Object) : void
      {
         if(param1.success)
         {
            if(TitleScreen.MC != null && Main.MC.contains(TitleScreen.MC))
            {
               TitleScreen.addBuypremiumMC();
            }
            else if(Inventory.MC != null && Interface.MC != null && Interface.MC.contains(Inventory.MC))
            {
               HeroInfo.removePremiumContent();
            }
         }
      }
      
      public static function openPurchasePage() : *
      {
      }
      
      public static function showPurchaseModal(param1:uint) : *
      {
         var _loc4_:* = undefined;
         modalWindow = new MovieClip();
         Main.MC.addChild(modalWindow);
         var _loc2_:* = new nightOverlay();
         modalWindow.addChild(_loc2_);
         _loc2_.alpha = 0.5;
         switch(param1)
         {
            case 1:
               _loc4_ = new intPremiumPurchaseProgress();
               modalWindow.addChild(_loc4_);
               break;
            case 2:
               _loc4_ = new intPremiumPurchaseFailed();
               modalWindow.addChild(_loc4_);
         }
         _loc4_.y = Math.round((Main.stageRef.stageHeight - _loc4_.height) / 2);
         _loc4_.x = Math.round((Main.stageRef.stageWidth - _loc4_.width) / 2) + 20;
         var _loc3_:* = new intGameMedBtn();
         _loc4_.addChild(_loc3_);
         _loc3_.btnName.text = "Close";
         _loc3_.x = Math.round(_loc4_.width / 2 - _loc3_.width / 2);
         _loc3_.y = Math.round(_loc4_.height - 80);
         _loc3_.mouseChildren = false;
         _loc3_.num = param1;
         _loc3_.addEventListener(MouseEvent.ROLL_OVER,Global.btnRollOver,false,0,true);
         _loc3_.addEventListener(MouseEvent.ROLL_OUT,Global.btnRollOut,false,0,true);
         _loc3_.addEventListener(MouseEvent.MOUSE_UP,closeModal,false,0,true);
         _loc3_.addEventListener(MouseEvent.MOUSE_UP,Global.buttonClickSound,false,0,true);
      }
      
      public static function closeModal(param1:MouseEvent) : *
      {
         Main.MC.removeChild(modalWindow);
         if(param1.target.num == 1)
         {
            modalCheckPurchase();
         }
      }
      
      public static function modalCheckPurchase() : *
      {
         agi.retrieveUserData(modalCheckPurchaseCallback,"PremPack1_Enabled");
      }
      
      public static function modalCheckPurchaseCallback(param1:Object) : *
      {
         if(param1.success)
         {
            switch(param1.data)
            {
               case 2:
                  if(TitleScreen.MC != null && Main.MC.contains(TitleScreen.MC))
                  {
                     TitleScreen.addPremiumTitle();
                     break;
                  }
                  Main.MC.removeChild(InventoryUpsell.MC);
                  AGI.hasPrem = true;
                  HeroInfo.addPremiumContent();
                  Inventory.curCategory = 0;
                  Inventory.showInterface();
                  break;
               case 1:
                  showPurchaseModal(2);
                  break;
               case 0:
                  showPurchaseModal(2);
                  break;
               case null:
                  showPurchaseModal(2);
            }
         }
         else
         {
            showPurchaseModal(2);
         }
      }
      
      private static function initAGQuests() : void
      {
      }
      
      private static function questLoadComplete(param1:Event) : void
      {
         achievementsAPI = param1.currentTarget.content;
         achievementsAPI.init({
            "apiKey":apiKey,
            "stage":Main.stageRef,
            "debug":true,
            "console":true
         });
      }
      
      public static function submitAchievement(param1:String, param2:Number = 1) : void
      {
         if(achievementsAPI == null)
         {
            return;
         }
         try
         {
            if(achievementsAPI.achievements != null)
            {
               achievementsAPI.achievements.submit({
                  "key":param1,
                  "progress":param2
               });
            }
         }
         catch(e:Error)
         {
         }
      }
      
      public static function steamAchievement(param1:String) : void
      {
         if(ExternalInterface.available)
         {
            try
            {
               ExternalInterface.call("steamUnlockAchievement",param1);
            }
            catch(e:Error)
            {
            }
         }
      }
      
      public static function steamRichPresence(param1:String, param2:String = null) : void
      {
         if(ExternalInterface.available)
         {
            try
            {
               ExternalInterface.call("steamRichPresence",param1,param2);
            }
            catch(e:Error)
            {
            }
         }
      }
      
      public static function steamSyncSaves() : void
      {
         if(ExternalInterface.available)
         {
            try
            {
               ExternalInterface.call("steamSyncSaves");
            }
            catch(e:Error)
            {
            }
         }
      }
   }
}

