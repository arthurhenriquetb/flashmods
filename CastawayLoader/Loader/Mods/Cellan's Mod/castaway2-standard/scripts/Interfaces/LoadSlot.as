package Interfaces
{
   import Enemies.*;
   import flash.display.MovieClip;
   import flash.events.MouseEvent;
   import flash.net.SharedObject;
   import flash.utils.getDefinitionByName;
   
   public class LoadSlot
   {
      
      private var MC:MovieClip;
      
      public var slotNum:uint;
      
      private var emptySlot:Boolean = false;
      
      private var saveData:*;
      
      private var activePetInfo:Array;
      
      private var isAutoSave:Boolean = false;
      
      private var isBackup:Boolean = false;
      
      public function LoadSlot(param1:uint, param2:Boolean = false, param3:Boolean = false, param4:String = null)
      {
         var _loc4_:uint = 0;
         super();
         this.slotNum = param1;
         if(param4 != null)
         {
            this.isBackup = true;
            this.saveData = SharedObject.getLocal(param4);
         }
         else if(param2)
         {
            this.isAutoSave = true;
            this.saveData = SharedObject.getLocal("c2SaveAuto");
         }
         else
         {
            this.saveData = SharedObject.getLocal("c2Save" + (this.slotNum - 1));
         }
         if(this.saveData.data.heroInfo == null)
         {
            this.emptySlot = true;
         }
         if(!this.emptySlot)
         {
            this.MC = new intSaveSlotBG();
            if(Interface.MC == null)
            {
               TitleLoad.slotMC.addChild(this.MC);
            }
            else
            {
               Load.slotMC.addChild(this.MC);
            }
         }
         else
         {
            this.MC = new intSaveSlotBlankBG();
            if(Interface.MC == null)
            {
               TitleLoad.slotMC.addChild(this.MC);
            }
            else
            {
               Load.slotMC.addChild(this.MC);
            }
         }
         this.MC.y = this.slotNum * 82 + 30;
         if(param3)
         {
            this.MC.y = (this.slotNum + 4) * 82 + 66;
         }
         if(!this.emptySlot)
         {
            this.MC.txtName.text = this.saveData.data.heroInfo.charName[0];
            this.MC.txtGold.text = Global.formatNumberWithCommas(this.saveData.data.heroInfo.gold[0]) + " G";
            this.MC.txtHP.text = this.saveData.data.heroInfo.HP[0] + " / " + Character.getMaxHPAmt(this.saveData.data.heroInfo.DEF[0]);
            this.MC.txtEXP.text = this.saveData.data.heroInfo.EXP[0] + " / " + Character.getEXPNeededAmt(this.saveData.data.heroInfo.lvl[0]);
            this.MC.txtDate.text = this.saveData.data.saveDate;
            Global.addLetterSpacing(this.MC.txtName,0.5);
            Global.addLetterSpacing(this.MC.txtHP,0.5);
            Global.addLetterSpacing(this.MC.txtEXP,0.5);
            Global.addLetterSpacing(this.MC.txtGold,0.5);
            Global.addLetterSpacing(this.MC.txtDate,0.5);
            this.activePetInfo = new Array();
            _loc4_ = 0;
            while(_loc4_ < this.saveData.data.petInfo.petArr[0].length)
            {
               if(this.saveData.data.petInfo.petArr[0][_loc4_][0] == true)
               {
                  this.activePetInfo = this.saveData.data.petInfo.petArr[0][_loc4_];
                  break;
               }
               _loc4_++;
            }
            if(this.isBackup)
            {
               try
               {
                  this.MC.txtAutoSave.text = "BACKUP";
               }
               catch(e:Error)
               {
               }
            }
            else if(!param2)
            {
               this.MC.txtAutoSave.visible = false;
            }
            else
            {
               try
               {
                  this.MC.txtAutoSave.text = "AUTO-SAVE";
               }
               catch(e:Error)
               {
               }
            }
            this.addHeroProfilePic();
            if(this.activePetInfo.length > 0)
            {
               this.addPetProfilePic();
            }
         }
         this.MC.mouseChildren = false;
         if(TitleLoad.ngPlusMode && !this.slotCompleted())
         {
            this.MC.alpha = 0.4;
            this.MC.mouseEnabled = false;
         }
         else
         {
            this.MC.addEventListener(MouseEvent.ROLL_OVER,Global.btnRollOver,false,0,true);
            this.MC.addEventListener(MouseEvent.ROLL_OUT,Global.btnRollOut,false,0,true);
            this.MC.addEventListener(MouseEvent.MOUSE_UP,this.loadGame);
            this.MC.addEventListener(MouseEvent.MOUSE_UP,Global.buttonClickSound,false,0,true);
         }
         if(!Main.cellanNavSelection)
         {
            if(this.MC.hasEventListener(MouseEvent.MOUSE_UP))
            {
               Main.cellanNavSelection = this.MC;
               this.MC.dispatchEvent(new MouseEvent(MouseEvent.ROLL_OVER,false));
            }
         }
      }
      
      private function slotCompleted() : Boolean
      {
         if(this.emptySlot || this.saveData == null || this.saveData.data == null || this.saveData.data.heroInfo == null)
         {
            return false;
         }
         if(this.saveData.data.heroInfo.gameCompleted == null)
         {
            return false;
         }
         return this.saveData.data.heroInfo.gameCompleted[0] == true;
      }
      
      private function addHeroProfilePic() : *
      {
         var _loc1_:* = new intSaveHeroBG();
         this.MC.addChild(_loc1_);
         _loc1_.x = 12;
         var _loc2_:* = new playerPortrait1();
         _loc1_.profilePic.addChild(_loc2_);
         _loc1_.levelTxt.text = this.saveData.data.heroInfo.lvl[0];
      }
      
      private function addPetProfilePic() : *
      {
         var _loc1_:* = new intSavePetBG();
         this.MC.addChild(_loc1_);
         _loc1_.x = 90;
         _loc1_.y = 12;
         var _loc2_:* = getDefinitionByName(this.activePetInfo[1]) as Class;
         var _loc3_:String = _loc2_.spriteName;
         var _loc4_:Class = getDefinitionByName(_loc3_) as Class;
         var _loc5_:* = new _loc4_();
         _loc1_.profilePic.addChild(_loc5_);
         _loc1_.levelTxt.text = this.activePetInfo[3];
         _loc5_.gotoAndStop(3);
         _loc5_.char.stop();
         _loc5_.x = _loc5_.char.width / 2;
         _loc5_.x += 25 - _loc5_.char.width / 2;
         _loc5_.x -= _loc5_.char.x;
         _loc5_.y = _loc5_.char.height / 2;
         _loc5_.y += 20 - _loc5_.char.height / 2;
         _loc5_.y -= _loc5_.char.y;
      }
      
      private function loadGame(param1:MouseEvent) : *
      {
         Load.loadGame(this.saveData.data,this.saveData,TitleLoad.ngPlusMode);
      }
   }
}

