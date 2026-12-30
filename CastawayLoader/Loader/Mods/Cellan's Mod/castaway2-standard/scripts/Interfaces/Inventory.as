package Interfaces
{
   import Enemies.SkullPixie;
   import Items.Egg;
   import Items.PetBlood;
   import flash.display.MovieClip;
   import flash.events.MouseEvent;
   
   public class Inventory extends InGame
   {
      
      public static var MC:MovieClip;
      
      public static var BG:MovieClip;
      
      public static var craftBtn:MovieClip;
      
      private static var slots:MovieClip;
      
      public static var itemArr:Array;
      
      public static var interfaceName:String = "Inventory";
      
      public static var interfaceBG:Class = intGameInventoryBG;
      
      public static var itemMenuOpen:Boolean = false;
      
      public static var curCategory:uint = 0;
      
      public function Inventory()
      {
         super();
      }
      
      public static function showInterface(param1:MouseEvent = null, param2:Object = null) : void
      {
         var _loc3_:* = undefined;
         addInterfaceBG(Inventory);
         addBG();
         addCatBtns();
         addSlots();
         if(Crafting.craftOpen)
         {
            _loc3_ = Interface.MC.getChildIndex(Crafting.MC);
            Interface.MC.setChildIndex(MC,_loc3_);
            addDragSlots();
         }
         addCraftBtn();
         if(param2 != null)
         {
            Crafting.init(null,param2);
         }
      }
      
      private static function addBG() : *
      {
         MC.y -= 35;
         if(Crafting.craftOpen == true)
         {
            MC.x = 25 + (Main.stageRef.stageWidth - 720) / 2;
         }
         closeBtn.y -= 4;
         BG = new intGameInventoryInfoBG();
         MC.addChild(BG);
         BG.x = 60;
         BG.y = 60;
         BG.txtWeight.text = getTotalWeight() + " / " + getMaxWeight();
         BG.txtGold.text = Global.formatNumberWithCommas(HeroInfo.gold);
         BG.txtItemName.text = "";
         BG.txtItemDesc.text = "";
         BG.txtItemWeight.text = "";
         if(curCategory == 0 || curCategory == 3)
         {
            BG.statsMC.visible = true;
         }
         else
         {
            BG.statsMC.visible = false;
         }
      }
      
      private static function addCatBtns() : *
      {
         var _loc3_:* = undefined;
         var _loc1_:* = new Array("Equipment","Items","Materials");
         var _loc2_:uint = 0;
         while(_loc2_ < _loc1_.length)
         {
            if(_loc1_[_loc2_] == "Premium")
            {
               _loc3_ = new intGameBtnRed();
            }
            else
            {
               _loc3_ = new intGameBtn();
            }
            BG.addChild(_loc3_);
            _loc3_.btnName.text = _loc1_[_loc2_];
            _loc3_.x = _loc2_ * 88 - 40;
            _loc3_.y = 30;
            _loc3_.name = _loc1_[_loc2_];
            _loc3_.num = _loc2_;
            _loc3_.mouseChildren = false;
            if(curCategory != _loc2_)
            {
               _loc3_.num = _loc2_;
               _loc3_.mouseChildren = false;
               _loc3_.addEventListener(MouseEvent.ROLL_OVER,Global.btnRollOver,false,0,true);
               _loc3_.addEventListener(MouseEvent.ROLL_OUT,Global.btnRollOut,false,0,true);
               _loc3_.addEventListener(MouseEvent.MOUSE_UP,changeCategory,false,0,true);
               _loc3_.addEventListener(MouseEvent.MOUSE_UP,Global.buttonClickSound,false,0,true);
            }
            else
            {
               _loc3_.addEventListener(MouseEvent.MOUSE_UP,changeCategory,false,0,true);
               _loc3_.gotoAndStop(2);
            }
            _loc2_++;
         }
         _loc3_ = new intGameBtn();
         BG.addChild(_loc3_);
         _loc3_.btnName.text = "Sort";
         _loc3_.name = "Sort";
         _loc3_.x = 224;
         _loc3_.y = 30;
         _loc3_.num = 6;
         _loc3_.mouseChildren = false;
         _loc3_.addEventListener(MouseEvent.ROLL_OVER,Global.btnRollOver,false,0,true);
         _loc3_.addEventListener(MouseEvent.ROLL_OUT,Global.btnRollOut,false,0,true);
         _loc3_.addEventListener(MouseEvent.MOUSE_UP,Global.buttonClickSound,false,0,true);
         _loc3_.addEventListener(MouseEvent.MOUSE_UP,changeCategory,false,0,true);
         if(curCategory == 0)
         {
            if(HeroInfo.inventoryEquipment.length > 28)
            {
               _loc3_ = new btnTimeArrow();
               BG.addChild(_loc3_);
               _loc3_.x = -15;
               _loc3_.y = 130;
               _loc3_.num = 4;
               _loc3_.mouseChildren = false;
               _loc3_.scaleX = 0.5;
               _loc3_.scaleY = 0.5;
               _loc3_.addEventListener(MouseEvent.ROLL_OVER,Global.btnRollOver,false,0,true);
               _loc3_.addEventListener(MouseEvent.ROLL_OUT,Global.btnRollOut,false,0,true);
               _loc3_.addEventListener(MouseEvent.MOUSE_UP,Global.buttonClickSound,false,0,true);
               _loc3_.addEventListener(MouseEvent.MOUSE_UP,changeCategory,false,0,true);
               _loc3_.name = "cellanPrevPage";
               _loc3_ = new btnTimeArrow();
               BG.addChild(_loc3_);
               _loc3_.x = 280;
               _loc3_.y = 130;
               _loc3_.num = 5;
               _loc3_.mouseChildren = false;
               _loc3_.scaleX = -0.5;
               _loc3_.scaleY = 0.5;
               _loc3_.addEventListener(MouseEvent.ROLL_OVER,Global.btnRollOver,false,0,true);
               _loc3_.addEventListener(MouseEvent.ROLL_OUT,Global.btnRollOut,false,0,true);
               _loc3_.addEventListener(MouseEvent.MOUSE_UP,Global.buttonClickSound,false,0,true);
               _loc3_.addEventListener(MouseEvent.MOUSE_UP,changeCategory,false,0,true);
               _loc3_.name = "cellanNextPage";
            }
         }
      }
      
      private static function changeCategory(param1:MouseEvent) : *
      {
         var _loc2_:* = param1.target.num;
         if(_loc2_ == curCategory)
         {
            return;
         }
         Main.MC.cellanInvSlot = null;
         Main.cellanNavSelection = null;
         if(_loc2_ == 6)
         {
            var _loc3_:* = HeroInfo.inventoryEquipment;
            var _loc4_:Array = ["Fists","Wooden Sword","Militia","Piercer","Regal Sword","Falcata","Scimitar","Scholar","Dartanian","Titan Scimitar","Widow\'s Claw","Razor Sword","Shank","Rusted Dagger","Trusty Dagger","Assassin Dagger","Cursed Kris","Stick","Peace Baton","Nail Bat","Vindicator","Paladin Mace","Morning Star","Apprentice Wand","Wizard Rod","Imp Branch","Staff of the Magi","Deadwood","Boomerang","Ninja Star","Emerald Dart","Sapphire Dart","Ruby Dart","Gold Ninja Star","Beetle Shield","Wooden Shield","Round Shield","Warrior\'s Shield","Blast Shield","Beetle God Shield","Leather Helmet","Leather Chest Armor","Leather Sleeves","Leather Leggings","Old Guard Helmet","Old Guard Chest Armor","Old Guard Sleeves","Old Guard Leggings","Plate Helmet","Plate Chest Armor","Plate Sleeves","Plate Leggings","Paladin Helmet","Paladin Chest Armor","Paladin Sleeves","Paladin Leggings","Golem Helmet","Golem Chest Armor","Golem Sleeves","Golem Leggings","Minotaur Helmet","Minotaur Chest Armor","Minotaur Sleeves"
            ,"Minotaur Leggings","Saint Helmet","Saint Chest Armor","Saint Sleeves","Saint Leggings","Arcane Pin","Fortune Medallion","Ice Shoes","Ring of Might","Sprint Boots"];
            var _loc5_:int = 1;
            while(_loc5_ < _loc3_.length)
            {
               var _loc6_:* = _loc3_[_loc5_];
               var _loc7_:int = _loc4_.indexOf(_loc6_[0].itemName);
               var _loc8_:Number = _loc5_;
               while(_loc8_ > 0)
               {
                  var _loc9_:* = _loc3_[_loc8_ - 1];
                  if(_loc4_.indexOf(_loc9_[0].itemName) <= _loc7_)
                  {
                     break;
                  }
                  _loc3_[_loc8_] = _loc9_;
                  _loc8_--;
               }
               _loc3_[_loc8_] = _loc6_;
               _loc5_++;
            }
            curCategory = 0;
            Main.MC.cellanEquipmentPage = 0;
         }
         else if(_loc2_ >= 4)
         {
            if(_loc2_ == 4)
            {
               _loc3_ = int(Main.MC.cellanEquipmentPage) - 1;
            }
            else
            {
               _loc3_ = int(Main.MC.cellanEquipmentPage) + 1;
            }
            if(_loc3_ < 0)
            {
               _loc3_ = int((HeroInfo.inventoryEquipment.length - 1) / 28);
            }
            else if(_loc3_ * 28 >= HeroInfo.inventoryEquipment.length)
            {
               _loc3_ = 0;
            }
            Main.MC.cellanEquipmentPage = _loc3_;
         }
         else
         {
            Main.MC.cellanEquipmentPage = 0;
            curCategory = _loc2_;
         }
         showInterface();
         if(param1.localX == 30000)
         {
            while(true)
            {
               if(_loc2_ >= 3)
               {
                  if(_loc2_ != 6)
                  {
                     break;
                  }
               }
               _loc3_ = BG.getChildByName(param1.target.name);
               if(_loc3_)
               {
                  Main.cellanNavSelection = _loc3_;
                  _loc3_.dispatchEvent(new MouseEvent(MouseEvent.ROLL_OVER,false));
               }
               break;
            }
         }
      }
      
      private static function addSlots() : *
      {
         var _loc6_:uint = 0;
         var _loc7_:* = undefined;
         var _loc8_:* = undefined;
         var _loc9_:String = null;
         itemMenuOpen = false;
         if(slots != null && BG.contains(slots))
         {
            BG.removeChild(slots);
         }
         var _loc1_:Array = getCatArray(curCategory);
         slots = new MovieClip();
         BG.addChild(slots);
         var _loc2_:* = 0;
         if(curCategory == 0)
         {
            _loc2_ = int(Main.MC.cellanEquipmentPage) * 28;
            if(_loc2_ >= _loc1_.length)
            {
               _loc2_ = 0;
               Main.MC.cellanEquipmentPage = 0;
            }
         }
         var _loc3_:uint = 0;
         var _loc4_:Array = new Array();
         itemArr = new Array();
         var _loc5_:uint = 0;
         while(_loc5_ < 4)
         {
            itemArr[_loc5_] = new Array();
            _loc6_ = 0;
            while(_loc6_ < 7)
            {
               _loc7_ = _loc1_[_loc2_];
               if(curCategory == 1 && _loc7_ == null && _loc3_ < HeroInfo.petBloodNum)
               {
                  _loc7_ = [PetBlood,1];
                  _loc9_ = getDeadPetName(_loc4_);
                  _loc3_++;
               }
               if(_loc7_ != null && _loc7_[0].itemName == "Monster Egg" && !_loc7_[2].isBoss || _loc7_ != null && _loc7_[0].itemName == "Pet Blood")
               {
                  _loc8_ = new InventorySlot(slots,_loc6_ * 38 + 2,_loc5_ * 38 + 60,_loc7_,_loc9_,false,_loc7_[2]);
               }
               else if(_loc7_ != null && _loc7_[0].itemName == "Skill Scroll")
               {
                  _loc8_ = new InventorySlot(slots,_loc6_ * 38 + 2,_loc5_ * 38 + 60,_loc7_,null,false,null,_loc7_[2]);
               }
               else
               {
                  if(_loc7_ != null && _loc7_[0].itemName == "Monster Egg" && Boolean(_loc7_[2].isBoss))
                  {
                     _loc7_ = null;
                  }
                  _loc8_ = new InventorySlot(slots,_loc6_ * 38 + 2,_loc5_ * 38 + 60,_loc7_);
               }
               _loc8_.slotMC.cellanSlotArray = _loc1_;
               _loc8_.slotMC.cellanSlotIndex = _loc2_;
               _loc8_.slotMC.addEventListener(MouseEvent.MOUSE_DOWN,_loc8_.slotRelease);
               if(!_loc7_)
               {
                  _loc8_.slotMC.addEventListener(MouseEvent.MOUSE_UP,_loc8_.slotRelease);
               }
               var _loc10_:* = Main.MC.cellanInvSlot;
               if(_loc10_)
               {
                  if(_loc7_)
                  {
                     if(_loc8_.slotMC.x == _loc10_.x)
                     {
                        if(_loc8_.slotMC.y == _loc10_.y)
                        {
                           Main.cellanNavSelection = _loc8_.slotMC;
                           Main.MC.cellanInvSlot = null;
                           _loc8_.slotRollOver(null);
                        }
                     }
                  }
               }
               _loc2_++;
               itemArr[_loc5_].push(_loc8_);
               _loc6_++;
            }
            _loc5_++;
         }
      }
      
      public static function addDragSlots() : *
      {
         var _loc2_:uint = 0;
         var _loc1_:uint = 0;
         while(_loc1_ < itemArr.length)
         {
            _loc2_ = 0;
            while(_loc2_ < itemArr[_loc1_].length)
            {
               itemArr[_loc1_][_loc2_].makeDraggable();
               _loc2_++;
            }
            _loc1_++;
         }
      }
      
      private static function getDeadPetName(param1:Array) : String
      {
         var _loc4_:uint = 0;
         var _loc2_:String = "";
         var _loc3_:uint = 0;
         while(_loc3_ < PetInfo.deadPets.length)
         {
            if(PetInfo.deadPets[_loc3_][5] == true)
            {
               if(param1.length == 0)
               {
                  _loc2_ = PetInfo.deadPets[_loc3_][1];
                  param1.push(0);
                  break;
               }
               _loc4_ = 0;
               while(_loc4_ < param1.length)
               {
                  if(_loc3_ != param1[_loc4_])
                  {
                     _loc2_ = PetInfo.deadPets[_loc3_][1];
                     param1.push(_loc3_);
                     break;
                  }
                  _loc4_++;
               }
            }
            _loc3_++;
         }
         return _loc2_;
      }
      
      public static function getCatArray(param1:uint) : Array
      {
         var _loc2_:Array = null;
         switch(param1)
         {
            case 0:
               _loc2_ = HeroInfo.inventoryEquipment;
               break;
            case 1:
               _loc2_ = HeroInfo.inventoryItems;
               break;
            case 2:
               _loc2_ = HeroInfo.inventoryMaterials;
               break;
            case 3:
               _loc2_ = HeroInfo.inventoryPremium;
         }
         return _loc2_;
      }
      
      public static function getTotalWeight() : uint
      {
         var _loc2_:uint = 0;
         var _loc1_:uint = 0;
         _loc2_ = 0;
         while(_loc2_ < HeroInfo.inventoryEquipment.length)
         {
            _loc1_ += HeroInfo.inventoryEquipment[_loc2_][0].itemWeight * HeroInfo.inventoryEquipment[_loc2_][1];
            _loc2_++;
         }
         _loc2_ = 0;
         for(; _loc2_ < HeroInfo.inventoryItems.length; _loc2_++)
         {
            if(HeroInfo.inventoryItems[_loc2_][0] === Egg)
            {
               if(HeroInfo.inventoryItems[_loc2_][2] === SkullPixie)
               {
                  continue;
               }
            }
            _loc1_ += HeroInfo.inventoryItems[_loc2_][0].itemWeight * HeroInfo.inventoryItems[_loc2_][1];
         }
         _loc2_ = 0;
         while(_loc2_ < HeroInfo.inventoryMaterials.length)
         {
            _loc1_ += HeroInfo.inventoryMaterials[_loc2_][0].itemWeight * HeroInfo.inventoryMaterials[_loc2_][1];
            _loc2_++;
         }
         return _loc1_;
      }
      
      public static function getMaxWeight() : uint
      {
         var _loc1_:uint = Math.round(HeroInfo.STR * 15 + HeroInfo.lvl * 2 + 50);
         if(HeroInfo.hasPremiumItems)
         {
            _loc1_ *= 2;
         }
         return _loc1_;
      }
      
      public static function removeItemFromInventory(param1:Object, param2:Boolean = true, param3:String = "", param4:Class = null) : *
      {
         var _loc5_:Array = null;
         var _loc7_:uint = 0;
         var _loc8_:uint = 0;
         var _loc9_:uint = 0;
         var _loc6_:Array = getCatArray(param1.itemCategory);
         if(param1.itemName == "Pet Blood")
         {
            _loc7_ = 0;
            while(_loc7_ < PetInfo.deadPets.length)
            {
               if(PetInfo.deadPets[_loc7_][1] == param3)
               {
                  PetInfo.deadPets[_loc7_][5] = false;
                  --HeroInfo.petBloodNum;
                  break;
               }
               _loc7_++;
            }
         }
         else
         {
            _loc8_ = 0;
            while(_loc8_ < _loc6_.length)
            {
               _loc5_ = _loc6_[_loc8_];
               if(param4 == null && _loc5_[0].itemName == param1.itemName || param4 != null && _loc5_[2] == param4)
               {
                  if(_loc5_[1] > 1)
                  {
                     --_loc5_[1];
                  }
                  else
                  {
                     _loc6_.splice(_loc8_,1);
                  }
                  if(param1.itemName == "Monster Egg")
                  {
                     _loc9_ = 0;
                     while(_loc9_ < Eggs.invEggs.length)
                     {
                        if(Eggs.invEggs[_loc9_] == _loc5_[2])
                        {
                           Eggs.invEggs.splice(_loc9_,1);
                           break;
                        }
                        _loc9_++;
                     }
                  }
                  break;
               }
               _loc8_++;
            }
         }
         if(param2 == true)
         {
            showInterface();
         }
         Interface.addQuickSlots();
         checkBurden();
      }
      
      public static function addItemToInventory(param1:Object, param2:Object = null, param3:Class = null) : *
      {
         var _loc4_:Array = null;
         var _loc7_:uint = 0;
         var _loc8_:uint = 0;
         var _loc5_:Array = getCatArray(param1.itemCategory);
         var _loc6_:Boolean = false;
         if(param1.itemName == "Pet Blood")
         {
            _loc7_ = 0;
            while(_loc7_ < PetInfo.deadPets.length)
            {
               if(PetInfo.deadPets[_loc7_][1] == param2.lootPetName)
               {
                  PetInfo.deadPets[_loc7_][5] = true;
                  ++HeroInfo.petBloodNum;
                  break;
               }
               _loc7_++;
            }
         }
         else if(param1.itemName == "Monster Egg")
         {
            _loc5_.push([param1,1,param2.eggClass]);
            Eggs.invEggs.push(param2.eggClass);
         }
         else if(param1.itemName == "Skill Scroll")
         {
            _loc5_.push([param1,1,param3]);
         }
         else
         {
            if(param1.stackable == true)
            {
               _loc8_ = 0;
               while(_loc8_ < _loc5_.length)
               {
                  _loc4_ = _loc5_[_loc8_];
                  if(_loc4_[0].itemName == param1.itemName)
                  {
                     ++_loc4_[1];
                     _loc6_ = true;
                     break;
                  }
                  _loc8_++;
               }
            }
            if(_loc6_ == false)
            {
               _loc5_.push([param1,1]);
            }
         }
         Interface.addQuickSlots();
         checkBurden();
      }
      
      public static function checkBurden() : *
      {
         if(getTotalWeight() > getMaxWeight())
         {
            TxtBox.addWarning(Interface.MC,410,"You are carrying too much weight and cannot move.");
         }
         else
         {
            TxtBox.removeWarning(Interface.MC);
         }
      }
      
      public static function isDuplicate(param1:Object) : Boolean
      {
         var _loc4_:Array = null;
         var _loc2_:Boolean = false;
         var _loc3_:Array = getCatArray(param1.itemCategory);
         var _loc5_:uint = 0;
         while(_loc5_ < _loc3_.length)
         {
            _loc4_ = _loc3_[_loc5_];
            if(_loc4_[0].itemName == param1.itemName && param1.stackable == true)
            {
               _loc2_ = true;
               break;
            }
            _loc5_++;
         }
         return _loc2_;
      }
      
      public static function checkInventoryForItem(param1:Object) : uint
      {
         var _loc2_:uint = 0;
         var _loc3_:Array = getCatArray(param1.itemCategory);
         var _loc4_:uint = 0;
         while(_loc4_ < _loc3_.length)
         {
            if(_loc3_[_loc4_][0].itemName == param1.itemName)
            {
               _loc2_ = uint(_loc3_[_loc4_][1]);
               break;
            }
            _loc4_++;
         }
         return _loc2_;
      }
      
      public static function isInventoryFull(param1:Object) : Boolean
      {
         var _loc2_:Boolean = false;
         var _loc3_:Array = getCatArray(param1.itemCategory);
         var _loc4_:uint = 0;
         var _loc5_:uint = 0;
         while(_loc5_ < _loc3_.length)
         {
            if(_loc3_[0] != null)
            {
               _loc4_++;
            }
            _loc5_++;
         }
         if(param1.invCategory == 1)
         {
            _loc4_ += HeroInfo.petBloodNum;
         }
         if(_loc4_ >= HeroInfo.inventoryLimit && isDuplicate(param1) == false)
         {
            return true;
         }
         return false;
      }
      
      public static function getInventoryAmt(param1:Object) : uint
      {
         var _loc2_:Array = getCatArray(param1.itemCategory);
         var _loc3_:uint = 0;
         var _loc4_:uint = 0;
         while(_loc4_ < _loc2_.length)
         {
            if(_loc2_[0] != null)
            {
               _loc3_++;
            }
            _loc4_++;
         }
         return _loc3_;
      }
      
      private static function addCraftBtn() : *
      {
         craftBtn = new btnCraft();
         MC.addChild(craftBtn);
         craftBtn.x = 50;
         craftBtn.y = 342;
         craftBtn.mouseChildren = false;
         craftBtn.addEventListener(MouseEvent.ROLL_OVER,Global.btnRollOver,false,0,true);
         craftBtn.addEventListener(MouseEvent.ROLL_OUT,Global.btnRollOut,false,0,true);
         craftBtn.addEventListener(MouseEvent.MOUSE_UP,Crafting.init,false,0,true);
         craftBtn.addEventListener(MouseEvent.MOUSE_UP,Global.buttonClickSound,false,0,true);
         if(Crafting.craftOpen)
         {
            disableCraftBtn();
         }
      }
      
      public static function disableCraftBtn() : *
      {
         craftBtn.gotoAndStop(1);
         craftBtn.alpha = 0.5;
         craftBtn.mouseEnabled = false;
      }
      
      public static function enableCraftBtn() : *
      {
         craftBtn.gotoAndStop(1);
         craftBtn.alpha = 1;
         craftBtn.mouseEnabled = true;
      }
   }
}

