package Interfaces
{
   import Armor.Arms.*;
   import Armor.Helmets.*;
   import Armor.Legs.*;
   import Armor.Torsos.*;
   import Attacks.*;
   import Enemies.*;
   import Items.*;
   import Quests.*;
   import Shields.*;
   import Spells.*;
   import Weapons.*;
   import Weapons.Clubs.*;
   import Weapons.Daggers.*;
   import Weapons.Hands.*;
   import Weapons.Ranged.*;
   import Weapons.Staves.*;
   import Weapons.Swords.*;
   import flash.display.MovieClip;
   import flash.events.MouseEvent;
   import flash.net.SharedObject;
   
   public class TitleLoad
   {
      
      public static var MC:MovieClip;
      
      public static var BG:MovieClip;
      
      private static var scrollBarMC:MovieClip;
      
      public static var slotMC:MovieClip;
      
      private static var saveData:SharedObject;
      
      public static var saveAuto:Object;
      
      public static var save0:Object;
      
      public static var save1:Object;
      
      public static var save2:Object;
      
      public static var interfaceName:String = "Load Game";
      
      public static var interfaceBG:Class = intGameLoadBG;
      
      public static var badLoad:Boolean = false;
      
      public static var ngPlusMode:Boolean = false;
      
      public function TitleLoad()
      {
         super();
      }
      
      public static function showInterface(param1:MouseEvent = null) : void
      {
         badLoad = false;
         addInterfaceBG();
         addBG();
         addCloseButton();
         addLoadSlots();
         addScrollPane();
      }
      
      private static function addInterfaceBG() : *
      {
         TitleScreen.addPauseOverlay();
         var _loc1_:Class = interfaceBG;
         MC = new _loc1_();
         Main.MC.addChild(MC);
         MC.x = 180 + (Main.stageRef.stageWidth - 720) / 2;
         MC.y = 70;
         MC.titleTxt.text = interfaceName;
      }
      
      private static function addBG() : *
      {
         MC.y -= 45;
         MC.x -= 140;
      }
      
      public static function closeInterface(param1:MouseEvent = null) : *
      {
         ngPlusMode = false;
         TitleScreen.removePauseOverlay();
         if(MC != null)
         {
            if(MC.parent != null)
            {
               MC.parent.removeChild(MC);
            }
            MC = null;
         }
      }
      
      private static function addLoadSlots() : *
      {
         var _loc1_:* = undefined;
         var _loc2_:* = undefined;
         var _loc3_:uint = 0;
         Main.cellanNavSelection = null;
         slotMC = new MovieClip();
         MC.addChild(slotMC);
         slotMC.x = 35;
         slotMC.y = 55;
         if(AGI.agi.isLoggedIn())
         {
            _loc1_ = new intSaveType();
            slotMC.addChild(_loc1_);
            _loc1_.txtType.text = "Global Saves";
            AGI.agi.retrieveUserData(AGI.getSaveCallback);
            saveAuto = new LoadSlotAGI(0,true);
            save0 = new LoadSlotAGI(1);
            save1 = new LoadSlotAGI(2);
            save2 = new LoadSlotAGI(3);
            _loc2_ = new intSaveType();
            slotMC.addChild(_loc2_);
            _loc2_.txtType.text = "Local Saves";
            _loc2_.y = 4 * 82 + 36;
            new LoadSlot(0,true,true);
            _loc3_ = 1;
            while(_loc3_ < 4)
            {
               new LoadSlot(_loc3_,false,true);
               _loc3_++;
            }
         }
         else
         {
            _loc2_ = new intSaveType();
            slotMC.addChild(_loc2_);
            _loc2_.txtType.text = "Local Saves";
            if(SharedObject.getLocal("c2SaveAuto") != null)
            {
               new LoadSlot(0,true);
            }
            _loc3_ = 1;
            while(_loc3_ < 4)
            {
               new LoadSlot(_loc3_);
               _loc3_++;
            }
         }
      }
      
      private static function addScrollPane() : *
      {
         scrollBarMC = new scrollPaneMC();
         MC.addChild(scrollBarMC);
         scrollBarMC.scrollMC.setSize(595,345);
         scrollBarMC.scrollMC.source = slotMC;
         scrollBarMC.x = 28;
         scrollBarMC.y = 50;
      }
      
      private static function addCloseButton() : *
      {
         var _loc1_:* = new intGameMedBtn();
         MC.addChild(_loc1_);
         _loc1_.btnName.text = "Cancel";
         _loc1_.x = 38;
         _loc1_.y = MC.height - 75;
         _loc1_.mouseChildren = false;
         _loc1_.addEventListener(MouseEvent.ROLL_OVER,Global.btnRollOver,false,0,true);
         _loc1_.addEventListener(MouseEvent.ROLL_OUT,Global.btnRollOut,false,0,true);
         _loc1_.addEventListener(MouseEvent.MOUSE_UP,closeInterface,false,0,true);
         _loc1_.addEventListener(MouseEvent.MOUSE_UP,Global.buttonClickSound,false,0,true);
      }
      
      private static function loadRefs() : *
      {
      }
   }
}

