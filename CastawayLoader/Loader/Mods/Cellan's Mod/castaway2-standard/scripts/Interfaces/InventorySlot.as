package Interfaces
{
   import Enemies.SkullPixie;
   import Weapons.Hands.Fists;
   import com.greensock.easing.*;
   import flash.display.MovieClip;
   import flash.display.Sprite;
   import flash.events.MouseEvent;
   import flash.text.TextField;
   import flash.text.TextFormat;
   import flash.utils.getDefinitionByName;
   
   public class InventorySlot
   {
      
      public var slotBG:MovieClip;
      
      public var slotMC:MovieClip;
      
      public var slotItem:Object;
      
      public var slotAmt:uint;
      
      public var amtTxt:MovieClip;
      
      public var slotItemIcon:MovieClip;
      
      public var slotMenu:MovieClip;
      
      public var slotPetName:String;
      
      public var slotEggClass:Class;
      
      public var skillClass:Class;
      
      public function InventorySlot(param1:MovieClip, param2:int, param3:int, param4:Array = null, param5:String = null, param6:Boolean = false, param7:Class = null, param8:Class = null)
      {
         super();
         this.slotMC = new MovieClip();
         param1.addChild(this.slotMC);
         this.slotBG = new intGameInventoryItemBG();
         this.slotMC.addChild(this.slotBG);
         if(param6 == true)
         {
            this.slotBG.alpha = 0;
         }
         this.slotMC.x = param2;
         this.slotMC.y = param3;
         if(param4 != null)
         {
            this.slotItem = param4[0];
            this.slotAmt = param4[1];
            if(param5 != null)
            {
               this.slotPetName = param5;
            }
            if(param7 != null)
            {
               this.slotEggClass = param7;
            }
            if(param8 != null)
            {
               this.skillClass = param8;
            }
            this.addItemIcon();
            this.slotMC.addEventListener(MouseEvent.ROLL_OVER,this.slotRollOver);
            this.slotMC.addEventListener(MouseEvent.ROLL_OUT,this.slotRollOut);
            this.slotMC.addEventListener(MouseEvent.MOUSE_UP,this.slotRelease);
            this.slotMC.addEventListener(MouseEvent.MOUSE_UP,Global.buttonClickSound,false,0,true);
            if(this.slotItem.itemCategory == 0 || this.slotItem.itemCategory == 3)
            {
               if(this.isItemEquipped())
               {
                  this.addEquippedIcon();
               }
            }
         }
      }
      
      private static function closeLearnedSkill(param1:MouseEvent) : *
      {
         Interface.MC.removeChild(param1.target.BG);
         Interface.MC.removeChild(param1.target.underlay);
      }
      
      private function addItemIcon() : void
      {
         var _loc1_:Class = null;
         if(this.slotItem.itemName == "Monster Egg")
         {
            _loc1_ = this.slotEggClass.eggIcon;
         }
         else
         {
            _loc1_ = this.slotItem.itemIco;
         }
         this.slotItemIcon = new _loc1_();
         this.slotMC.addChild(this.slotItemIcon);
         this.slotItemIcon.x = this.slotItemIcon.y = 15;
         if(this.slotAmt > 1)
         {
            this.amtTxt = new intGameInventoryItemAmt();
            this.slotMC.addChild(this.amtTxt);
            this.amtTxt.txtAmt.text = this.slotAmt;
            this.amtTxt.x = 5;
            this.amtTxt.y = 16;
            if(this.slotItem.itemCategory == 0 || this.slotItem.itemCategory == 3)
            {
               this.amtTxt.y = 0;
            }
         }
         if(HeroInfo.cellanCosmetics)
         {
            while(true)
            {
               if(this.slotItem.itemCategory != 0)
               {
                  if(this.slotItem.itemCategory != 3)
                  {
                     break;
                  }
               }
               var _loc5_:* = 0;
               if(HeroInfo.cellanCosmetics["hidden_" + this.slotItem.equipmentType] == this.slotItem)
               {
                  _loc5_ = 1;
               }
               else if(HeroInfo.cellanCosmetics[this.slotItem.equipmentType] != this.slotItem)
               {
                  break;
               }
               var _loc4_:Sprite = new Sprite();
               _loc4_.mouseEnabled = false;
               _loc4_.mouseChildren = false;
               _loc4_.graphics.beginFill(_loc5_ ? (70 << 16) + (70 << 8) + 70 : (130 << 16) + (64 << 8) + 14);
               _loc4_.graphics.drawCircle(23,6,7);
               _loc4_.graphics.endFill();
               _loc4_.graphics.beginFill(_loc5_ ? (155 << 16) + (155 << 8) + 155 : (255 << 16) + (163 << 8) + 44);
               _loc4_.graphics.drawCircle(23,6,6);
               _loc4_.graphics.endFill();
               _loc4_.graphics.beginFill(_loc5_ ? (210 << 16) + (210 << 8) + 210 : (255 << 16) + (200 << 8) + 107);
               _loc4_.graphics.drawCircle(23,4,4);
               _loc4_.graphics.endFill();
               var _loc3_:TextField = new TextField();
               _loc5_ = new TextFormat("_sans",10,0,true);
               _loc5_.align = "center";
               _loc3_.defaultTextFormat = _loc5_;
               _loc3_.text = "C";
               _loc3_.width = 16;
               _loc3_.height = 18;
               _loc3_.x = 15;
               _loc3_.y = -3;
               _loc3_.mouseEnabled = false;
               _loc3_.selectable = false;
               _loc4_.addChild(_loc3_);
               this.slotMC.addChild(_loc4_);
               break;
            }
         }
      }
      
      private function isInventoryScreenOpen() : Boolean
      {
         var _loc1_:Boolean = false;
         if(Inventory.MC != null && Interface.MC.contains(Inventory.MC))
         {
            _loc1_ = true;
         }
         return _loc1_;
      }
      
      public function slotRollOver(param1:MouseEvent) : *
      {
         if(!Inventory.itemMenuOpen)
         {
            this.slotBG.alpha = 1;
            this.slotBG.gotoAndStop(2);
            if(this.isInventoryScreenOpen() == true)
            {
               Inventory.BG.txtItemName.text = "";
               if(this.slotItem.itemName == "Pet Blood")
               {
                  Inventory.BG.txtItemName.text += this.slotPetName + "\'s Blood";
               }
               else if(this.slotItem.itemName == "Skill Scroll")
               {
                  Inventory.BG.txtItemName.text += this.skillClass.atkName + " Scroll";
               }
               else
               {
                  Inventory.BG.txtItemName.text += this.slotItem.itemName;
               }
               Inventory.BG.txtItemDesc.text = "";
               Global.equipmentCompareFitName(Inventory.BG.txtItemName,Inventory.BG.txtItemWeight.x - Inventory.BG.txtItemName.x - 8);
               if(this.slotItem.itemCategory == 0 || this.slotItem.itemCategory == 3 && this.slotItem.equipmentType == "weapon")
               {
                  if(this.slotItem.statSTR > 0)
                  {
                     Inventory.BG.txtSTR.text = "+" + this.slotItem.statSTR;
                  }
                  else
                  {
                     Inventory.BG.txtSTR.text = "0";
                  }
                  if(this.slotItem.statDEF > 0)
                  {
                     Inventory.BG.txtDEF.text = "+" + this.slotItem.statDEF;
                  }
                  else
                  {
                     Inventory.BG.txtDEF.text = "0";
                  }
                  if(this.slotItem.statAGI > 0)
                  {
                     Inventory.BG.txtAGI.text = "+" + this.slotItem.statAGI;
                  }
                  else
                  {
                     Inventory.BG.txtAGI.text = "0";
                  }
                  if(this.slotItem.statMAG > 0)
                  {
                     Inventory.BG.txtMAG.text = "+" + this.slotItem.statMAG;
                  }
                  else
                  {
                     Inventory.BG.txtMAG.text = "0";
                  }
               }
               Inventory.BG.txtItemDesc.text += this.slotItem.itemDesc;
               if(this.slotItem.itemName == "Pet Blood")
               {
                  Inventory.BG.txtItemDesc.text += ", " + this.slotPetName + ".";
               }
               else if(this.slotItem.itemName == "Monster Egg")
               {
                  Inventory.BG.txtItemDesc.text = "The egg of a " + this.slotEggClass.charName;
               }
               else if(this.slotItem.itemName == "Skill Scroll")
               {
                  if(this.skillClass.atkType == "Spell")
                  {
                     Inventory.BG.txtItemDesc.text = "Allows you to learn the " + this.skillClass.atkName + " Spell";
                  }
                  else
                  {
                     Inventory.BG.txtItemDesc.text = "Allows you to learn the " + this.skillClass.atkName + " Attack";
                  }
               }
               Inventory.BG.txtItemWeight.text = "Weight: " + (this.slotEggClass === SkullPixie ? 0 : this.slotItem.itemWeight);
               if(!Crafting.craftOpen)
               {
                  Global.equipmentCompareShow(this.slotItem,Inventory.MC);
               }
            }
         }
      }
      
      public function slotRollOut(param1:MouseEvent = null) : *
      {
         if(!Inventory.itemMenuOpen)
         {
            if(this.isInventoryScreenOpen())
            {
               Global.equipmentCompareHide();
            }
            this.slotBG.gotoAndStop(1);
            if(this.isInventoryScreenOpen() == true)
            {
               Inventory.BG.txtItemName.text = "";
               Inventory.BG.txtItemDesc.text = "";
               Inventory.BG.txtItemWeight.text = "";
               if(this.slotItem.itemCategory == 0 || this.slotItem.itemCategory == 3 && this.slotItem.equipmentType == "weapon")
               {
                  Inventory.BG.txtSTR.text = "";
                  Inventory.BG.txtDEF.text = "";
                  Inventory.BG.txtAGI.text = "";
                  Inventory.BG.txtMAG.text = "";
               }
            }
            else
            {
               this.slotBG.alpha = 0;
            }
         }
      }
      
      public function slotRelease(param1:MouseEvent) : *
      {
         loop1:
         while(true)
         {
            if(param1)
            {
               if(param1.currentTarget == Main.stageRef)
               {
                  Main.MC.cellanDragSource = null;
                  Main.stageRef.removeEventListener(MouseEvent.MOUSE_UP,this.slotRelease);
                  return;
               }
               if(this.isInventoryScreenOpen())
               {
                  if(!Crafting.craftOpen)
                  {
                     if(!Inventory.itemMenuOpen)
                     {
                        var _loc7_:* = this.slotMC.cellanSlotArray;
                        if(_loc7_)
                        {
                           var _loc8_:* = int(this.slotMC.cellanSlotIndex);
                           if(param1.type == MouseEvent.MOUSE_DOWN)
                           {
                              if(this.slotItem)
                              {
                                 if(!param1.ctrlKey)
                                 {
                                    if(!param1.altKey)
                                    {
                                       if(!param1.shiftKey)
                                       {
                                          if(_loc7_[_loc8_])
                                          {
                                             Main.MC.cellanDragSource = this.slotMC;
                                             Main.stageRef.addEventListener(MouseEvent.MOUSE_UP,this.slotRelease);
                                          }
                                       }
                                    }
                                 }
                              }
                              return;
                           }
                           var _loc9_:* = Main.MC.cellanDragSource;
                           Main.MC.cellanDragSource = null;
                           loop2:
                           while(true)
                           {
                              while(true)
                              {
                                 if(_loc9_)
                                 {
                                    if(_loc9_.cellanSlotArray == _loc7_)
                                    {
                                       var _loc6_:* = int(_loc9_.cellanSlotIndex);
                                       if(_loc6_ != _loc8_)
                                       {
                                          _loc9_ = _loc7_[_loc6_];
                                          if(_loc9_)
                                          {
                                             if(_loc8_ < _loc7_.length)
                                             {
                                                _loc7_[_loc6_] = _loc7_[_loc8_];
                                                _loc7_[_loc8_] = _loc9_;
                                                break;
                                             }
                                             _loc7_.splice(_loc6_,1);
                                             _loc7_.push(_loc9_);
                                             break;
                                          }
                                       }
                                    }
                                 }
                                 if(param1.ctrlKey)
                                 {
                                    if(!param1.shiftKey)
                                    {
                                       if(this.slotItem)
                                       {
                                          _loc9_ = _loc7_[_loc8_];
                                          if(_loc9_)
                                          {
                                             _loc7_.splice(_loc8_,1);
                                             _loc7_.unshift(_loc9_);
                                             Main.MC.cellanEquipmentPage = 0;
                                             Main.MC.cellanInvSlot = null;
                                             break;
                                          }
                                       }
                                       break loop2;
                                    }
                                 }
                                 break loop1;
                              }
                              Main.cellanNavSelection = null;
                              Inventory.showInterface();
                              break;
                           }
                           return;
                        }
                     }
                  }
               }
            }
            break;
         }
         if(!this.slotItem)
         {
            return;
         }
         if(this.isInventoryScreenOpen())
         {
            if(Inventory.BG.contains(this.slotMC))
            {
               Main.MC.cellanInvSlot = this.slotMC;
            }
         }
         if(param1)
         {
            if(param1.localX == 30000)
            {
               if(Crafting.craftOpen)
               {
                  if(this.slotItemIcon)
                  {
                     if(this.slotItemIcon.alpha > 0.5)
                     {
                        while(true)
                        {
                           if(Crafting.slot1)
                           {
                              if(Crafting.slot2)
                              {
                                 break;
                              }
                              _loc7_ = 1;
                           }
                           else
                           {
                              _loc7_ = 0;
                           }
                           _loc8_ = new this.slotItem.itemIco();
                           Crafting.MC.addChild(_loc8_);
                           _loc9_ = Crafting.MC.getChildByName("slotBG" + _loc7_);
                           _loc8_.x = _loc9_.x + 15;
                           _loc8_.y = _loc9_.y + 15;
                           _loc8_.itemObj = this.slotItem;
                           _loc8_.slotObject = this;
                           Crafting.disableInventoryIcon(this);
                           Crafting.addToSlot(_loc7_,_loc8_);
                           Crafting.enableInventoryIcon(this,true);
                           Crafting.checkEnableCreateButton();
                           break;
                        }
                     }
                  }
                  return;
               }
            }
         }
         if(param1)
         {
            if(param1.shiftKey)
            {
               if(this.isInventoryScreenOpen())
               {
                  if(!Crafting.craftOpen)
                  {
                     if(this.slotItem)
                     {
                        while(true)
                        {
                           if(this.slotItem.itemCategory != 0)
                           {
                              if(this.slotItem.itemCategory != 3)
                              {
                                 break;
                              }
                           }
                           _loc6_ = this.slotItem.equipmentType;
                           if(_loc6_ != "weapon")
                           {
                              if(_loc6_ != "shield")
                              {
                                 if(_loc6_ != "armorHelmet")
                                 {
                                    if(_loc6_ != "armorTorso")
                                    {
                                       if(_loc6_ != "armorArms")
                                       {
                                          if(_loc6_ != "armorLegs")
                                          {
                                             break;
                                          }
                                       }
                                    }
                                 }
                              }
                           }
                           if(!HeroInfo.cellanCosmetics)
                           {
                              HeroInfo.cellanCosmetics = {};
                           }
                           if(param1.ctrlKey)
                           {
                              if(HeroInfo.cellanCosmetics["hidden_" + _loc6_] == this.slotItem)
                              {
                                 HeroInfo.cellanCosmetics["hidden_" + _loc6_] = null;
                              }
                              else
                              {
                                 HeroInfo.cellanCosmetics["hidden_" + _loc6_] = this.slotItem;
                                 HeroInfo.cellanCosmetics[_loc6_] = null;
                              }
                           }
                           else
                           {
                              HeroInfo.cellanCosmetics["hidden_" + _loc6_] = null;
                              if(HeroInfo.cellanCosmetics[_loc6_] == this.slotItem)
                              {
                                 HeroInfo.cellanCosmetics[_loc6_] = null;
                              }
                              else
                              {
                                 HeroInfo.cellanCosmetics[_loc6_] = this.slotItem;
                              }
                           }
                           if(HeroInfo.Obj)
                           {
                              HeroInfo.Obj.equip();
                           }
                           Inventory.showInterface();
                           return;
                        }
                     }
                  }
               }
            }
         }
         var _loc2_:Array = null;
         var _loc3_:uint = 0;
         var _loc4_:* = undefined;
         if(this.isInventoryScreenOpen() == true && !Crafting.craftOpen)
         {
            if(Inventory.itemMenuOpen == false)
            {
               Inventory.itemMenuOpen = true;
               this.slotMenu = new MovieClip();
               this.slotMenu.name = "slotMenu";
               Inventory.BG.addChild(this.slotMenu);
               switch(this.slotItem.itemCategory)
               {
                  case 0:
                  case 3:
                     if(this.isItemEquipped())
                     {
                        _loc2_ = new Array(["Un-Equip",this.unequipSlotItem],["Dispose",this.disposeSlotItem],["Cancel",this.closeMenu]);
                     }
                     else if(this.slotItem.itemName == "Pet Blood" || this.slotItem.itemName == "Monster Egg" || Boolean(this.slotItem.unusable))
                     {
                        _loc2_ = new Array(["Dispose",this.disposeSlotItem],["Cancel",this.closeMenu]);
                     }
                     else
                     {
                        _loc2_ = new Array(["Equip",this.equipSlotItem],["Dispose",this.disposeSlotItem],["Cancel",this.closeMenu]);
                     }
                     break;
                  case 1:
                     if(this.slotItem.itemName == "Pet Blood" || this.slotItem.itemName == "Monster Egg" || Boolean(this.slotItem.unusable))
                     {
                        _loc2_ = new Array(["Dispose",this.disposeSlotItem],["Cancel",this.closeMenu]);
                     }
                     else if(this.slotItem.itemName == "Skill Scroll")
                     {
                        _loc2_ = new Array(["Learn Skill",this.learnSkill],["Dispose",this.disposeSlotItem],["Cancel",this.closeMenu]);
                     }
                     else if(this.slotItem.petOnly != null && this.slotItem.petOnly == true && PetInfo.Obj == null)
                     {
                        _loc2_ = new Array(["Quick Slot",this.chooseQuickSlot],["Dispose",this.disposeSlotItem],["Cancel",this.closeMenu]);
                     }
                     else if(Boolean(this.slotItem.targeted) && PetInfo.Obj != null)
                     {
                        _loc2_ = new Array(["Use",this.pickItemTarget],["Quick Slot",this.chooseQuickSlot],["Dispose",this.disposeSlotItem],["Cancel",this.closeMenu]);
                     }
                     else
                     {
                        _loc2_ = new Array(["Use",this.useSlotItem],["Quick Slot",this.chooseQuickSlot],["Dispose",this.disposeSlotItem],["Cancel",this.closeMenu]);
                     }
                     break;
                  case 2:
                     _loc2_ = new Array(["Dispose",this.disposeSlotItem],["Cancel",this.closeMenu]);
               }
               _loc3_ = 0;
               while(_loc3_ < _loc2_.length)
               {
                  _loc4_ = new intGameBtn();
                  this.slotMenu.addChild(_loc4_);
                  _loc4_.btnName.text = _loc2_[_loc3_][0];
                  _loc4_.x = this.slotMC.x + 24;
                  _loc4_.y = this.slotMC.y + 8 + _loc3_ * 22;
                  _loc4_.btnFunc = _loc2_[_loc3_][1];
                  _loc4_.addEventListener(MouseEvent.ROLL_OVER,Global.btnRollOver,false,0,true);
                  _loc4_.addEventListener(MouseEvent.ROLL_OUT,Global.btnRollOut,false,0,true);
                  _loc4_.addEventListener(MouseEvent.MOUSE_UP,_loc4_.btnFunc,false,0,true);
                  _loc4_.addEventListener(MouseEvent.MOUSE_UP,Global.buttonClickSound,false,0,true);
                  _loc3_++;
               }
            }
         }
         else if(!Crafting.craftOpen)
         {
            if(Boolean(this.slotItem.targeted) && PetInfo.Obj != null)
            {
               this.pickItemTarget();
            }
            else
            {
               this.useSlotItem();
            }
         }
      }
      
      public function useSlotItem(param1:MouseEvent = null, param2:Object = null) : *
      {
         var _loc3_:* = this.slotItem;
         if(!(this.slotItem.petOnly != null && this.slotItem.petOnly == true && PetInfo.Obj == null))
         {
            if(param2 == null)
            {
               _loc3_.init(HeroInfo.Obj);
            }
            else
            {
               _loc3_.init(param2);
            }
            this.removeSlotItem();
         }
         if(this.isInventoryScreenOpen() == false)
         {
            this.closeMenu();
         }
         Main.stageRef.focus = Main.stageRef;
      }
      
      private function pickItemTarget(param1:MouseEvent = null) : *
      {
         var _loc4_:* = undefined;
         if(this.isInventoryScreenOpen() == true)
         {
            Inventory.BG.removeChild(this.slotMenu);
            this.slotMenu = new MovieClip();
            Inventory.BG.addChild(this.slotMenu);
         }
         else
         {
            this.slotMenu = new MovieClip();
            Interface.MC.addChild(this.slotMenu);
            this.slotMenu.x = this.slotMC.x - 10;
            this.slotMenu.y = this.slotMC.y + 160;
         }
         var _loc2_:Array = new Array(["Hero",this.chooseTarget],["Pet",this.chooseTarget],["Cancel",this.closeMenu]);
         var _loc3_:uint = 0;
         while(_loc3_ < _loc2_.length)
         {
            _loc4_ = new intGameBtn();
            this.slotMenu.addChild(_loc4_);
            _loc4_.btnName.text = _loc2_[_loc3_][0];
            _loc4_.x = this.slotMC.x + 24;
            if(this.isInventoryScreenOpen() == true)
            {
               _loc4_.y = this.slotMC.y + 8 + _loc3_ * 22;
            }
            else
            {
               _loc4_.y = _loc3_ * 22;
            }
            _loc4_.mouseChildren = false;
            if(_loc3_ == 0)
            {
               _loc4_.btnTarget = HeroInfo.Obj;
            }
            else if(_loc3_ == 1)
            {
               _loc4_.btnTarget = PetInfo.Obj;
            }
            _loc4_.addEventListener(MouseEvent.ROLL_OVER,Global.btnRollOver,false,0,true);
            _loc4_.addEventListener(MouseEvent.ROLL_OUT,Global.btnRollOut,false,0,true);
            _loc4_.addEventListener(MouseEvent.MOUSE_UP,_loc2_[_loc3_][1],false,0,true);
            _loc4_.addEventListener(MouseEvent.MOUSE_UP,Global.buttonClickSound,false,0,true);
            _loc3_++;
         }
      }
      
      private function chooseTarget(param1:MouseEvent) : *
      {
         var _loc2_:Object = param1.target.btnTarget;
         this.useSlotItem(null,_loc2_);
      }
      
      private function learnSkill(param1:MouseEvent = null) : *
      {
         if(this.doesHeroKnowSkill() == false)
         {
            if(this.skillClass.atkType == "Spell")
            {
               HeroInfo.atksMagic.push(this.skillClass);
            }
            else
            {
               HeroInfo.atksAttacks.push(this.skillClass);
            }
            this.removeSlotItem();
            this.showLearnedSkillAlert();
         }
         else
         {
            AlertBox.addAlert(Interface.MC,240,"You cannot learn a skill more than once.",AlertBox.removeAlert);
         }
      }
      
      private function showLearnedSkillAlert() : *
      {
         var _loc1_:* = Global.fullScreenOverlay(nightOverlay);
         Interface.MC.addChild(_loc1_);
         _loc1_.alpha = 0.5;
         var _loc2_:* = new intGameInventorySkillLearnedBG();
         Interface.MC.addChild(_loc2_);
         _loc2_.x = 243 + (Main.stageRef.stageWidth - 720) / 2;
         _loc2_.y = 150 + (Main.stageRef.stageHeight - 480) / 2;
         _loc2_.underlay = _loc1_;
         var _loc3_:Class = getDefinitionByName(this.skillClass.atkIco) as Class;
         var _loc4_:* = new _loc3_();
         _loc2_.addChild(_loc4_);
         _loc4_.x = 100;
         _loc4_.y = 35;
         _loc2_.nameTxt.text = "You have learned " + this.skillClass.atkName + "!";
         var _loc5_:* = new intGameMedBtn();
         _loc2_.addChild(_loc5_);
         _loc5_.btnName.text = "OK";
         _loc5_.x = 70;
         _loc5_.y = 120;
         _loc5_.BG = _loc2_;
         _loc5_.underlay = _loc1_;
         _loc5_.mouseChildren = false;
         _loc5_.addEventListener(MouseEvent.ROLL_OVER,Global.btnRollOver,false,0,true);
         _loc5_.addEventListener(MouseEvent.ROLL_OUT,Global.btnRollOut,false,0,true);
         _loc5_.addEventListener(MouseEvent.MOUSE_UP,InventorySlot.closeLearnedSkill,false,0,true);
         _loc5_.addEventListener(MouseEvent.MOUSE_UP,Global.buttonClickSound,false,0,true);
      }
      
      private function doesHeroKnowSkill() : Boolean
      {
         var _loc2_:uint = 0;
         var _loc1_:Boolean = false;
         _loc2_ = 0;
         while(_loc2_ < HeroInfo.atksMagic.length)
         {
            if(HeroInfo.atksMagic[_loc2_] == this.skillClass)
            {
               _loc1_ = true;
               break;
            }
            _loc2_++;
         }
         _loc2_ = 0;
         while(_loc2_ < HeroInfo.atksAttacks.length)
         {
            if(HeroInfo.atksAttacks[_loc2_] == this.skillClass)
            {
               _loc1_ = true;
               break;
            }
            _loc2_++;
         }
         return _loc1_;
      }
      
      public function isItemEquipped() : Boolean
      {
         var _loc1_:Boolean = false;
         if(HeroInfo.weapon != null && HeroInfo.weapon.itemName == this.slotItem.itemName)
         {
            _loc1_ = true;
         }
         if(HeroInfo.armorHelmet != null && HeroInfo.armorHelmet.itemName == this.slotItem.itemName)
         {
            _loc1_ = true;
         }
         if(HeroInfo.armorTorso != null && HeroInfo.armorTorso.itemName == this.slotItem.itemName)
         {
            _loc1_ = true;
         }
         if(HeroInfo.armorArms != null && HeroInfo.armorArms.itemName == this.slotItem.itemName)
         {
            _loc1_ = true;
         }
         if(HeroInfo.armorLegs != null && HeroInfo.armorLegs.itemName == this.slotItem.itemName)
         {
            _loc1_ = true;
         }
         if(HeroInfo.shield != null && HeroInfo.shield.itemName == this.slotItem.itemName)
         {
            _loc1_ = true;
         }
         if(HeroInfo.accessory.length > 0 && Equipment.isItemEquipped(this.slotItem))
         {
            _loc1_ = true;
         }
         return _loc1_;
      }
      
      public function equipSlotItem(param1:MouseEvent = null) : *
      {
         var _loc2_:* = HeroInfo[this.slotItem.equipmentType];
         if(_loc2_ == null || this.slotItem.equipmentType == "accessory")
         {
            this.equipCharacter();
         }
         else
         {
            if(this.slotItem.equipmentType == "weapon" && Boolean(HeroInfo.Obj.weapon.ranged))
            {
               Interface.removeRangedInfo();
            }
            if(this.slotItem.equipmentType != "accessory")
            {
               this.unequipCharacter(_loc2_);
            }
            this.equipCharacter();
         }
         if(this.slotItem.equipmentType == "weapon" && Boolean(this.slotItem.ranged))
         {
            Interface.addRangedInfo();
         }
         if(!HeroInfo.IntroMap2Equip && this.slotItem.itemName == "Stick")
         {
            HeroInfo.IntroMap2Equip = true;
            TutorialWeapons.showInterface();
         }
      }
      
      public function unequipSlotItem(param1:MouseEvent = null) : *
      {
         if(this.slotItem.equipmentType == "weapon" && Boolean(this.slotItem.ranged))
         {
            Interface.removeRangedInfo();
         }
         this.unequipCharacter(this.slotItem);
         Inventory.showInterface();
         if(HeroInfo.weapon == null)
         {
            Equipment.equipItem(Fists);
         }
      }
      
      public function equipCharacter() : *
      {
         Equipment.equipItem(this.slotItem);
         this.addEquippedIcon();
         this.closeMenu();
         Inventory.showInterface();
         HeroInfo.Obj.equip();
      }
      
      public function unequipCharacter(param1:Object) : *
      {
         Equipment.unequipItem(param1);
         HeroInfo.Obj.equip();
      }
      
      public function addEquippedIcon() : *
      {
         var _loc1_:* = new itemIcoEquip();
         this.slotMC.addChild(_loc1_);
         --_loc1_.x;
      }
      
      public function disposeSlotItem(param1:MouseEvent = null) : *
      {
         var _loc5_:* = undefined;
         Inventory.BG.removeChild(this.slotMenu);
         this.slotMenu = new MovieClip();
         Inventory.BG.addChild(this.slotMenu);
         var _loc2_:Array = new Array(["Yes",this.removeSlotItem],["No",this.closeMenu]);
         var _loc3_:uint = 0;
         while(_loc3_ < _loc2_.length)
         {
            _loc5_ = new intGameBtn();
            this.slotMenu.addChild(_loc5_);
            _loc5_.btnName.text = _loc2_[_loc3_][0];
            _loc5_.x = this.slotMC.x + 24;
            _loc5_.y = this.slotMC.y + 8 + _loc3_ * 22;
            _loc5_.mouseChildren = false;
            _loc5_.num = _loc3_;
            _loc5_.addEventListener(MouseEvent.ROLL_OVER,Global.btnRollOver,false,0,true);
            _loc5_.addEventListener(MouseEvent.ROLL_OUT,Global.btnRollOut,false,0,true);
            _loc5_.addEventListener(MouseEvent.MOUSE_UP,_loc2_[_loc3_][1],false,0,true);
            _loc5_.addEventListener(MouseEvent.MOUSE_UP,Global.buttonClickSound,false,0,true);
            _loc3_++;
         }
         var _loc4_:MovieClip = new intGameInventoryDisposeWarning();
         this.slotMenu.addChild(_loc4_);
         _loc4_.x = this.slotMC.x + 24;
         _loc4_.y = this.slotMC.y + 8 - 22;
      }
      
      public function removeSlotItem(param1:MouseEvent = null) : *
      {
         var _loc2_:Class = this.skillClass;
         if(this.slotItem.itemCategory == 0 && this.isItemEquipped() && this.slotAmt == 1 || this.slotItem.itemCategory == 3 && this.isItemEquipped() && this.slotAmt == 1)
         {
            this.unequipCharacter(HeroInfo[this.slotItem.equipmentType]);
         }
         if(this.slotItem.itemName == "Monster Egg" && this.slotEggClass != null)
         {
            _loc2_ = this.slotEggClass;
         }
         Inventory.removeItemFromInventory(this.slotItem,this.isInventoryScreenOpen(),this.slotPetName,_loc2_);
      }
      
      public function closeMenu(param1:MouseEvent = null) : *
      {
         if(this.isInventoryScreenOpen() == true)
         {
            Inventory.BG.removeChild(this.slotMenu);
         }
         else if(this.slotMenu != null && Interface.MC.contains(this.slotMenu))
         {
            Interface.MC.removeChild(this.slotMenu);
         }
         Inventory.itemMenuOpen = false;
         this.slotRollOut();
         if(this.isInventoryScreenOpen())
         {
            if(Inventory.BG.contains(this.slotMC))
            {
               Main.cellanNavSelection = this.slotMC;
               this.slotRollOver(null);
            }
         }
      }
      
      public function makeDraggable() : *
      {
         if(this.slotItemIcon != null)
         {
            this.slotMC.addEventListener(MouseEvent.MOUSE_DOWN,this.icoDrag);
            if(Crafting.slot1 != null && Crafting.slot1 == this.slotItem)
            {
               Crafting.slot1InvSlot = this;
               if(this.amtTxt != null)
               {
                  this.amtTxt.txtAmt.text = this.slotAmt - Crafting.slot1Amt;
                  if(Number(this.amtTxt.txtAmt.text) == 0)
                  {
                     this.amtTxt.visible = false;
                  }
               }
               if(Crafting.slot1Amt == this.slotAmt)
               {
                  Crafting.disableInventoryIcon(this);
               }
            }
            if(Crafting.slot2 != null && Crafting.slot2 == this.slotItem)
            {
               Crafting.slot2InvSlot = this;
               if(this.amtTxt != null)
               {
                  this.amtTxt.txtAmt.text = this.slotAmt - Crafting.slot2Amt;
                  if(Crafting.slot1 != null && Crafting.slot1 == this.slotItem)
                  {
                     this.amtTxt.txtAmt.text = this.slotAmt - Crafting.slot2Amt - Crafting.slot1Amt;
                  }
                  if(Number(this.amtTxt.txtAmt.text) == 0)
                  {
                     this.amtTxt.visible = false;
                  }
               }
               if(Crafting.slot2Amt == this.slotAmt)
               {
                  Crafting.disableInventoryIcon(this);
               }
               if(Crafting.slot1 != null && Crafting.slot1 == this.slotItem)
               {
                  if(Crafting.slot2Amt + Crafting.slot1Amt == this.slotAmt)
                  {
                     Crafting.disableInventoryIcon(this);
                  }
               }
            }
         }
      }
      
      private function icoDrag(param1:MouseEvent) : *
      {
         if(this.slotItemIcon.alpha > 0.5)
         {
            Crafting.addDragItemIcon(this.slotItem,this.slotItemIcon,this);
         }
      }
      
      public function chooseQuickSlot(param1:MouseEvent) : *
      {
         var _loc3_:* = undefined;
         Inventory.BG.removeChild(this.slotMenu);
         this.slotMenu = new MovieClip();
         Inventory.BG.addChild(this.slotMenu);
         var _loc2_:uint = 0;
         while(_loc2_ < 5)
         {
            _loc3_ = new intGameBtn();
            this.slotMenu.addChild(_loc3_);
            _loc3_.btnName.text = "Slot " + (_loc2_ + 1);
            _loc3_.x = this.slotMC.x + 24;
            _loc3_.y = this.slotMC.y + 8 + _loc2_ * 22;
            _loc3_.mouseChildren = false;
            _loc3_.num = _loc2_;
            _loc3_.addEventListener(MouseEvent.ROLL_OVER,Global.btnRollOver,false,0,true);
            _loc3_.addEventListener(MouseEvent.ROLL_OUT,Global.btnRollOut,false,0,true);
            _loc3_.addEventListener(MouseEvent.MOUSE_UP,this.addToQuickSlot,false,0,true);
            _loc3_.addEventListener(MouseEvent.MOUSE_UP,Global.buttonClickSound,false,0,true);
            _loc2_++;
         }
      }
      
      public function addToQuickSlot(param1:MouseEvent) : *
      {
         var _loc2_:uint = 0;
         while(_loc2_ < HeroInfo.quickSlots.length)
         {
            if(HeroInfo.quickSlots[_loc2_] != null && HeroInfo.quickSlots[_loc2_][0].itemName == this.slotItem.itemName)
            {
               HeroInfo.quickSlots[_loc2_] = null;
               break;
            }
            _loc2_++;
         }
         HeroInfo.quickSlots[param1.target.num] = [this.slotItem,this.slotAmt];
         this.closeMenu();
         Interface.addQuickSlots();
      }
   }
}

