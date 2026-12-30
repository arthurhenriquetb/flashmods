package Interfaces
{
   import Crafting.Combinations;
   import com.greensock.easing.*;
   import fl.controls.ScrollPolicy;
   import flash.display.MovieClip;
   import flash.events.MouseEvent;
   import flash.text.*;
   
   public class RecipeBook
   {
      
      public static var MC:MovieClip;
      
      public static var BG:MovieClip;
      
      public static var infoMC:MovieClip;
      
      private static var questDesc:TextField;
      
      private static var questRequirements:TextField;
      
      private static var questRewards:TextField;
      
      private static var questRewardIcons:MovieClip;
      
      private static var alertUnderlay:MovieClip;
      
      private static var closeBtn:MovieClip;
      
      private static var curItem:Object;
      
      public function RecipeBook()
      {
         super();
      }
      
      public static function init(param1:MouseEvent = null, param2:int = -99) : *
      {
         addInterface();
         addBG();
         addCloseBtn();
         if(param2 == -99)
         {
            addItems();
            addScrollPane();
         }
         else
         {
            curItem = HeroInfo.itemsCrafted[param2];
            BG.questTitleTxt.text = curItem.itemName;
            addItemDescription();
            addItemsNeeded();
            addBackButton();
         }
      }
      
      private static function addBG() : *
      {
         BG = new intGameActiveQuestInfoBG();
         MC.addChild(BG);
         BG.y += 7;
         BG.questTitleTxt.text = "Craft Combinations Discovered";
         infoMC = new MovieClip();
         BG.addChild(infoMC);
      }
      
      private static function addInterface() : *
      {
         alertUnderlay = Global.fullScreenOverlay(nightOverlay);
         Interface.MC.addChild(alertUnderlay);
         alertUnderlay.alpha = 0.5;
         MC = new intGameActiveQuestsBG();
         Interface.MC.addChild(MC);
         MC.x = 180 + (Main.stageRef.stageWidth - 720) / 2;
         MC.y = 20;
         MC.titleTxt.text = "Recipe Book";
      }
      
      private static function addItems() : *
      {
         var _loc2_:Object = null;
         var _loc3_:* = undefined;
         var _loc1_:uint = 0;
         while(_loc1_ < HeroInfo.itemsCrafted.length)
         {
            _loc2_ = HeroInfo.itemsCrafted[_loc1_];
            _loc3_ = new btnQuestListingName();
            infoMC.addChild(_loc3_);
            _loc3_.x = 39;
            _loc3_.y = 95 + _loc1_ * 32;
            _loc3_.mouseChildren = false;
            _loc3_.questTitleTxt.text = HeroInfo.itemsCrafted[_loc1_].itemName;
            _loc3_.num = _loc1_;
            _loc3_.addEventListener(MouseEvent.ROLL_OVER,itemNameOver,false,0,true);
            _loc3_.addEventListener(MouseEvent.ROLL_OUT,itemNameOut,false,0,true);
            _loc3_.addEventListener(MouseEvent.MOUSE_UP,showItemInfo,false,0,true);
            _loc3_.addEventListener(MouseEvent.MOUSE_UP,Global.buttonClickSound,false,0,true);
            _loc1_++;
         }
      }
      
      private static function itemNameOver(param1:MouseEvent) : *
      {
         var _loc2_:* = param1.target;
         _loc2_.gotoAndStop(2);
         _loc2_.questTitleTxt.text = HeroInfo.itemsCrafted[_loc2_.num].itemName;
      }
      
      private static function itemNameOut(param1:MouseEvent) : *
      {
         var _loc2_:* = param1.target;
         param1.target.gotoAndStop(1);
         _loc2_.questTitleTxt.text = HeroInfo.itemsCrafted[_loc2_.num].itemName;
      }
      
      private static function showItemInfo(param1:MouseEvent) : *
      {
         closeInterface();
         var _loc2_:* = param1.target.num;
         init(param1,_loc2_);
      }
      
      private static function getCombo(param1:Object) : String
      {
         var _loc4_:* = undefined;
         var _loc2_:String = param1.itemName + ":  ";
         var _loc3_:uint = 0;
         while(_loc3_ < Combinations.craftCombinations.length)
         {
            _loc4_ = Combinations.craftCombinations[_loc3_];
            if(_loc4_[0][0] == param1)
            {
               _loc2_ += _loc4_[1][0][1] + " x " + _loc4_[1][0][0].itemName + " + " + _loc4_[1][1][1] + " x " + _loc4_[1][1][0].itemName;
               break;
            }
            _loc3_++;
         }
         return _loc2_;
      }
      
      private static function addScrollPane() : *
      {
         var _loc1_:* = new scrollPaneMC();
         MC.addChild(_loc1_);
         _loc1_.scrollMC.setSize(305,300);
         _loc1_.scrollMC.source = infoMC;
         _loc1_.scrollMC.horizontalScrollPolicy = ScrollPolicy.OFF;
         _loc1_.x = 39;
         _loc1_.y = 92;
         infoMC.x -= 39;
         infoMC.y -= 90;
      }
      
      private static function addItemDescription() : *
      {
         questDesc = addTextField(infoMC,curItem.itemDesc,12,"0x3e3831");
         questDesc.width = 280;
         questDesc.x = 42;
         questDesc.y = 90;
      }
      
      private static function addItemsNeeded() : *
      {
         var _loc1_:* = addTextField(infoMC,"Combination Required",12,"0x3e3831",true);
         _loc1_.width = 280;
         _loc1_.x = 42;
         _loc1_.y = questDesc.y + questDesc.height + 10;
         questRewards = addTextField(infoMC,getComboItems(curItem),12,"0x3e3831");
         questRewards.width = 280;
         questRewards.x = 53 + 20;
         questRewards.y = _loc1_.y + _loc1_.height - 2 + 10;
         questRewardIcons.x = 53;
         questRewardIcons.y = questRewards.y + 8;
      }
      
      private static function getComboItems(param1:Object) : String
      {
         var _loc3_:uint = 0;
         var _loc5_:* = undefined;
         var _loc6_:* = undefined;
         questRewardIcons = new MovieClip();
         infoMC.addChild(questRewardIcons);
         var _loc2_:String = "";
         var _loc4_:uint = 0;
         while(_loc4_ < Combinations.craftCombinations.length)
         {
            _loc5_ = Combinations.craftCombinations[_loc4_];
            if(_loc5_[0][0] == param1)
            {
               _loc3_ = 0;
               while(_loc3_ < 2)
               {
                  _loc2_ += _loc5_[1][_loc3_][1] + " x " + _loc5_[1][_loc3_][0].itemName;
                  if(_loc5_[1][_loc3_][1] > 1)
                  {
                     _loc2_ += "s";
                  }
                  if(_loc4_ != 1)
                  {
                     _loc2_ += "\n\n";
                  }
                  _loc6_ = new _loc5_[1][_loc3_][0].itemIco();
                  questRewardIcons.addChild(_loc6_);
                  _loc6_.y = _loc3_ * 28;
                  _loc3_++;
               }
            }
            _loc4_++;
         }
         return _loc2_;
      }
      
      private static function addBackButton() : *
      {
         var _loc1_:* = new intGameMedBtn();
         BG.addChild(_loc1_);
         _loc1_.name = "Back";
         _loc1_.x = 42;
         _loc1_.y = 365;
         _loc1_.btnName.text = "Back";
         _loc1_.mouseChildren = false;
         _loc1_.addEventListener(MouseEvent.ROLL_OVER,Global.btnRollOver,false,0,true);
         _loc1_.addEventListener(MouseEvent.ROLL_OUT,Global.btnRollOut,false,0,true);
         _loc1_.addEventListener(MouseEvent.MOUSE_UP,reloadList,false,0,true);
         _loc1_.addEventListener(MouseEvent.MOUSE_UP,Global.buttonClickSound,false,0,true);
      }
      
      private static function reloadList(param1:MouseEvent = null) : *
      {
         closeInterface();
         init(null,-99);
      }
      
      public static function addTextField(param1:MovieClip, param2:String, param3:uint, param4:String, param5:Boolean = false, param6:Boolean = false) : TextField
      {
         var _loc7_:TextFormat = new TextFormat();
         _loc7_.color = param4;
         _loc7_.size = param3;
         if(param5)
         {
            _loc7_.font = "Helvetica Neue Bold";
         }
         else
         {
            _loc7_.font = "Helvetica Neue Medium";
         }
         if(param6)
         {
            _loc7_.align = "right";
         }
         var _loc8_:TextField = new TextField();
         _loc8_.htmlText = param2;
         _loc8_.embedFonts = true;
         _loc8_.antiAliasType = AntiAliasType.ADVANCED;
         _loc8_.selectable = false;
         _loc8_.autoSize = TextFieldAutoSize.LEFT;
         _loc8_.wordWrap = true;
         _loc8_.setTextFormat(_loc7_);
         param1.addChild(_loc8_);
         return _loc8_;
      }
      
      private static function addCloseBtn() : *
      {
         closeBtn = new btnCloseX();
         MC.addChild(closeBtn);
         closeBtn.name = "closeBtn";
         closeBtn.x = 345;
         closeBtn.y = 7;
         closeBtn.addEventListener(MouseEvent.ROLL_OVER,Global.btnRollOver,false,0,true);
         closeBtn.addEventListener(MouseEvent.ROLL_OUT,Global.btnRollOut,false,0,true);
         closeBtn.addEventListener(MouseEvent.MOUSE_UP,closeInterface,false,0,true);
         closeBtn.addEventListener(MouseEvent.MOUSE_UP,Global.buttonClickSound,false,0,true);
      }
      
      public static function closeInterface(param1:MouseEvent = null) : *
      {
         Interface.MC.removeChild(MC);
         Interface.MC.removeChild(alertUnderlay);
      }
   }
}

