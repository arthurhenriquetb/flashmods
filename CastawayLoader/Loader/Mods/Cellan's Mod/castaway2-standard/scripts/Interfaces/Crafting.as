package Interfaces
{
   import Crafting.Combinations;
   import Effects.Night;
   import Effects.Shake;
   import com.greensock.TweenMax;
   import com.greensock.easing.*;
   import flash.display.MovieClip;
   import flash.events.Event;
   import flash.events.MouseEvent;
   import flash.geom.Point;
   import flash.utils.setTimeout;
   
   public class Crafting
   {
      
      public static var MC:MovieClip;
      
      private static var closeBtn:MovieClip;
      
      private static var createBtn:MovieClip;
      
      private static var recipeBtn:MovieClip;
      
      private static var successOverlay:MovieClip;
      
      private static var successBox:MovieClip;
      
      private static var slotArr:Array;
      
      public static var checkSlotEvent:Event;
      
      public static var slotTouching:MovieClip;
      
      public static var slot1:Object;
      
      public static var slot1MC:MovieClip;
      
      public static var slot1Amt:uint;
      
      public static var slot1InvSlot:Object;
      
      public static var slot2:Object;
      
      public static var slot2MC:MovieClip;
      
      public static var slot2Amt:uint;
      
      public static var slot2InvSlot:Object;
      
      public static var removeBtn1:MovieClip;
      
      public static var removeBtn2:MovieClip;
      
      public static var addBtn1:MovieClip;
      
      public static var addBtn2:MovieClip;
      
      private static var forgeTile:Object;
      
      public static var craftOpen:Boolean = false;
      
      public function Crafting()
      {
         super();
      }
      
      public static function init(param1:MouseEvent = null, param2:Object = null) : *
      {
         forgeTile = null;
         Inventory.showInterface();
         craftOpen = true;
         new TweenMax(Inventory.MC,1,{
            "x":25 + (Main.stageRef.stageWidth - 720) / 2,
            "ease":Strong.easeOut
         });
         Inventory.disableCraftBtn();
         addInterface();
         slot1 = null;
         slot1MC = null;
         slot1Amt = 1;
         slot1InvSlot = null;
         slot2 = null;
         slot2MC = null;
         slot2Amt = 1;
         slot2InvSlot = null;
         if(param2 != null)
         {
            forgeTile = param2;
            addForgeItems();
         }
      }
      
      private static function addInterface() : *
      {
         MC = new intGameCraftingBG();
         Interface.MC.addChild(MC);
         MC.x = 360 + 160 + (Main.stageRef.stageWidth - 720) / 2;
         MC.y = 160;
         MC.alpha = 0;
         new TweenMax(MC,1,{
            "x":360 + (Main.stageRef.stageWidth - 720) / 2,
            "alpha":1,
            "delay":0.2,
            "ease":Strong.easeOut
         });
         MC.titleTxt.text = "";
         addItemSlots();
         Inventory.addDragSlots();
         addCreateButton();
         addRecipeButton();
         disableCreateButton();
         addCloseBtn();
      }
      
      private static function addItemSlots() : *
      {
         var _loc2_:MovieClip = null;
         slotArr = new Array();
         var _loc1_:uint = 0;
         while(_loc1_ < 2)
         {
            _loc2_ = new intGameInventoryItemBG();
            _loc2_.name = "slotBG" + _loc1_;
            MC.addChild(_loc2_);
            _loc2_.x = 22 + _loc1_ * 85;
            _loc2_.y = 95;
            slotArr.push(_loc2_);
            _loc1_++;
         }
      }
      
      public static function addDragItemIcon(param1:Object, param2:MovieClip, param3:Object) : *
      {
         var _loc4_:* = new param1.itemIco();
         MC.addChild(_loc4_);
         disableInventoryIcon(param3);
         var _loc5_:Point = Night.localToLocal(Main.stageRef,MC);
         _loc4_.x = _loc5_.x + Main.stageRef.mouseX;
         _loc4_.y = _loc5_.y + Main.stageRef.mouseY;
         _loc4_.itemObj = param1;
         _loc4_.slotObject = param3;
         _loc4_.startDrag();
         checkSlotEvent = _loc4_.addEventListener(Event.ENTER_FRAME,checkOnSlot,false,0,true);
         _loc4_.addEventListener(MouseEvent.MOUSE_UP,icoRelease);
         _loc4_.addEventListener(MouseEvent.MOUSE_UP,Global.buttonClickSound,false,0,true);
      }
      
      private static function checkOnSlot(param1:Event) : *
      {
         param1.target.num = null;
         var _loc2_:* = null;
         var _loc3_:uint = 0;
         while(_loc3_ < slotArr.length)
         {
            if(param1.target.hitTestObject(slotArr[_loc3_]))
            {
               param1.target.num = _loc3_;
               param1.target.slot = slotArr[_loc3_];
               _loc2_ = slotArr[_loc3_];
               break;
            }
            _loc3_++;
         }
      }
      
      private static function icoRelease(param1:MouseEvent) : *
      {
         var _loc2_:* = param1.target;
         _loc2_.stopDrag();
         if(_loc2_.num != null)
         {
            _loc2_.x = _loc2_.slot.x + 15;
            _loc2_.y = _loc2_.slot.y + 15;
            addToSlot(_loc2_.num,_loc2_);
            enableInventoryIcon(_loc2_.slotObject,true);
         }
         else
         {
            _loc2_.parent.removeChild(_loc2_);
            enableInventoryIcon(_loc2_.slotObject,false);
         }
         _loc2_.removeEventListener(Event.ENTER_FRAME,checkOnSlot);
         _loc2_.removeEventListener(MouseEvent.MOUSE_UP,icoRelease);
         _loc2_.addEventListener(MouseEvent.MOUSE_UP,Global.buttonClickSound,false,0,true);
         checkEnableCreateButton();
      }
      
      public static function addToSlot(param1:uint, param2:MovieClip, param3:Boolean = false) : *
      {
         var _loc4_:* = param1 + 1;
         if(param2.getChildByName("amtTxt"))
         {
            param2.removeChild(param2.getChildByName("amtTxt"));
         }
         var _loc5_:* = new intGameInventoryItemAmt();
         param2.addChild(_loc5_);
         _loc5_.x = -10;
         _loc5_.y = 1;
         _loc5_.name = "amtTxt";
         if(Crafting["slot" + _loc4_] != null)
         {
            if(!param3)
            {
               MC.removeChild(Crafting["slot" + _loc4_ + "MC"]);
            }
            else if(Number(Crafting["slot" + _loc4_ + "InvSlot"].amtTxt.txtAmt.text) == 1)
            {
               Crafting["addBtn" + _loc4_].visible = false;
            }
            if(Crafting["slot" + _loc4_] != param2.itemObj)
            {
               enableInventoryIcon(Crafting["slot" + _loc4_ + "InvSlot"],false);
               if(Crafting["slot" + _loc4_ + "InvSlot"].amtTxt != null)
               {
                  Crafting["slot" + _loc4_ + "InvSlot"].amtTxt.visible = true;
                  Crafting["slot" + _loc4_ + "InvSlot"].amtTxt.txtAmt.text = Number(Crafting["slot" + _loc4_ + "Amt"]) + Number(Crafting["slot" + _loc4_ + "InvSlot"].amtTxt.txtAmt.text);
               }
               Crafting["slot" + _loc4_ + "Amt"] = 1;
               if(Crafting["addBtn" + _loc4_] != null && Crafting["addBtn" + _loc4_].visible == false && param2.slotObject.amtTxt != null)
               {
                  Crafting["addBtn" + _loc4_].visible = true;
               }
               else if(Crafting["addBtn" + _loc4_] == null && param2.slotObject.amtTxt != null)
               {
                  addAddButton(_loc4_);
               }
               else if(Crafting["addBtn" + _loc4_] != null && param2.slotObject.amtTxt == null)
               {
                  Crafting["addBtn" + _loc4_].visible = false;
               }
            }
            else if(_loc4_ == 1)
            {
               var _loc7_:Number = slot1Amt + 1;
               slot1Amt = _loc7_;
            }
            else
            {
               _loc7_ = slot2Amt + 1;
               slot2Amt = _loc7_;
            }
            if(Crafting["slot" + _loc4_ + "Amt"] > 1)
            {
               _loc5_.txtAmt.text = Crafting["slot" + _loc4_ + "Amt"];
            }
         }
         else
         {
            addRemoveButton(_loc4_);
            if(param2.slotObject.amtTxt != null)
            {
               addAddButton(_loc4_);
            }
         }
         Crafting["slot" + _loc4_] = param2.itemObj;
         Crafting["slot" + _loc4_ + "MC"] = param2;
         Crafting["slot" + _loc4_ + "InvSlot"] = param2.slotObject;
         if(param2.slotObject.amtTxt != null)
         {
            param2.slotObject.amtTxt.txtAmt.text = Number(param2.slotObject.amtTxt.txtAmt.text) - 1;
            if(Number(param2.slotObject.amtTxt.txtAmt.text) == 0)
            {
               param2.slotObject.amtTxt.visible = false;
               disableInventoryIcon(param2.slotObject);
            }
         }
      }
      
      public static function enableInventoryIcon(param1:Object, param2:Boolean = false) : *
      {
         if(!param2)
         {
            param1.slotItemIcon.alpha = 1;
            param1.slotItemIcon.mouseEnabled = true;
         }
         else if(param1.amtTxt != null && Number(param1.amtTxt.txtAmt.text) > 0)
         {
            param1.slotItemIcon.alpha = 1;
            param1.slotItemIcon.mouseEnabled = true;
         }
      }
      
      public static function disableInventoryIcon(param1:Object) : *
      {
         param1.slotItemIcon.alpha = 0.5;
         param1.slotMC.mouseEnabled = false;
      }
      
      private static function addRemoveButton(param1:uint) : *
      {
         var _loc2_:* = new btnCraftRemove();
         MC.addChild(_loc2_);
         _loc2_.x = 20 + (param1 - 1) * 85;
         _loc2_.y = 128;
         _loc2_.mouseChildren = false;
         _loc2_.num = param1;
         if(param1 == 1)
         {
            removeBtn1 = _loc2_;
         }
         else
         {
            removeBtn2 = _loc2_;
         }
         _loc2_.addEventListener(MouseEvent.ROLL_OVER,Global.btnRollOver,false,0,true);
         _loc2_.addEventListener(MouseEvent.ROLL_OUT,Global.btnRollOut,false,0,true);
         _loc2_.addEventListener(MouseEvent.MOUSE_DOWN,removeSlotItem,false,0,true);
         _loc2_.addEventListener(MouseEvent.MOUSE_UP,Global.buttonClickSound,false,0,true);
      }
      
      private static function removeSlotItem(param1:MouseEvent) : *
      {
         var _loc2_:* = param1.target;
         var _loc3_:uint = uint(_loc2_.num);
         if(Crafting["slot" + _loc3_ + "InvSlot"].amtTxt != null)
         {
            Crafting["slot" + _loc3_ + "InvSlot"].amtTxt.visible = true;
            Crafting["slot" + _loc3_ + "InvSlot"].amtTxt.txtAmt.text = Number(Crafting["slot" + _loc3_ + "InvSlot"].amtTxt.txtAmt.text) + Crafting["slot" + _loc3_ + "Amt"];
         }
         enableInventoryIcon(Crafting["slot" + _loc3_ + "InvSlot"],false);
         MC.removeChild(Crafting["slot" + _loc3_ + "MC"]);
         Crafting["slot" + _loc3_] = null;
         Crafting["slot" + _loc3_ + "Amt"] = 1;
         Crafting["slot" + _loc3_ + "InvSlot"] = null;
         if(Crafting["addBtn" + _loc3_] != null)
         {
            if(Crafting["addBtn" + _loc3_].parent != null)
            {
               Crafting["addBtn" + _loc3_].parent.removeChild(Crafting["addBtn" + _loc3_]);
            }
            Crafting["addBtn" + _loc3_] = null;
         }
         MC.removeChild(_loc2_);
         if(_loc3_ == 1)
         {
            removeBtn1 = null;
         }
         else
         {
            removeBtn2 = null;
         }
         checkEnableCreateButton();
      }
      
      private static function addAddButton(param1:uint) : *
      {
         var _loc2_:* = new btnCraftAdd();
         MC.addChild(_loc2_);
         _loc2_.x = 20 + (param1 - 1) * 85;
         _loc2_.y = 78;
         _loc2_.mouseChildren = false;
         _loc2_.num = param1;
         if(param1 == 1)
         {
            addBtn1 = _loc2_;
         }
         else
         {
            addBtn2 = _loc2_;
         }
         _loc2_.addEventListener(MouseEvent.ROLL_OVER,Global.btnRollOver,false,0,true);
         _loc2_.addEventListener(MouseEvent.ROLL_OUT,Global.btnRollOut,false,0,true);
         _loc2_.addEventListener(MouseEvent.MOUSE_DOWN,addSlotItem,false,0,true);
         _loc2_.addEventListener(MouseEvent.MOUSE_UP,Global.buttonClickSound,false,0,true);
      }
      
      private static function addSlotItem(param1:MouseEvent) : *
      {
         var _loc2_:* = param1.target;
         var _loc3_:uint = uint(_loc2_.num);
         if(Crafting["slot" + _loc3_ + "InvSlot"].amtTxt != null && Number(Crafting["slot" + _loc3_ + "InvSlot"].amtTxt.txtAmt.text) > 0)
         {
            addToSlot(_loc3_ - 1,Crafting["slot" + _loc3_ + "MC"],true);
            enableInventoryIcon(Crafting["slot" + _loc3_ + "MC"].slotObject,true);
         }
      }
      
      private static function addCreateButton() : *
      {
         createBtn = new btnCraftCreate();
         MC.addChild(createBtn);
         createBtn.x = 170;
         createBtn.y = 95;
         createBtn.mouseChildren = false;
         createBtn.addEventListener(MouseEvent.ROLL_OVER,Global.btnRollOver,false,0,true);
         createBtn.addEventListener(MouseEvent.ROLL_OUT,Global.btnRollOut,false,0,true);
         createBtn.addEventListener(MouseEvent.MOUSE_UP,checkCombination,false,0,true);
         createBtn.addEventListener(MouseEvent.MOUSE_UP,Global.buttonClickSound,false,0,true);
      }
      
      private static function disableCreateButton() : *
      {
         createBtn.gotoAndStop(1);
         createBtn.alpha = 0.5;
         createBtn.mouseEnabled = false;
      }
      
      private static function enableCreateButton() : *
      {
         createBtn.gotoAndStop(1);
         createBtn.alpha = 1;
         createBtn.mouseEnabled = true;
      }
      
      public static function checkEnableCreateButton() : *
      {
         if(slot1 != null && slot2 != null)
         {
            enableCreateButton();
         }
         else
         {
            disableCreateButton();
         }
      }
      
      private static function addRecipeButton() : *
      {
         recipeBtn = new intGameBtn();
         MC.addChild(recipeBtn);
         recipeBtn.btnName.text = "Recipe Book";
         recipeBtn.x = 235;
         recipeBtn.y = 80;
         recipeBtn.mouseChildren = false;
         recipeBtn.addEventListener(MouseEvent.ROLL_OVER,Global.btnRollOver,false,0,true);
         recipeBtn.addEventListener(MouseEvent.ROLL_OUT,Global.btnRollOut,false,0,true);
         recipeBtn.addEventListener(MouseEvent.MOUSE_UP,loadRecipes,false,0,true);
         recipeBtn.addEventListener(MouseEvent.MOUSE_UP,Global.buttonClickSound,false,0,true);
      }
      
      private static function disableRecipeButton() : *
      {
         recipeBtn.gotoAndStop(1);
         recipeBtn.alpha = 0.5;
         recipeBtn.mouseEnabled = false;
      }
      
      private static function enableRecipeButton() : *
      {
         recipeBtn.gotoAndStop(1);
         recipeBtn.alpha = 1;
         recipeBtn.mouseEnabled = true;
      }
      
      private static function loadRecipes(param1:MouseEvent) : void
      {
         RecipeBook.init();
      }
      
      private static function checkCombination(param1:MouseEvent) : *
      {
         var _loc3_:Object = null;
         var _loc4_:int = 0;
         var _loc5_:uint = 0;
         var _loc6_:* = undefined;
         var _loc7_:* = undefined;
         var _loc8_:* = undefined;
         var _loc9_:* = undefined;
         var _loc10_:* = undefined;
         disableCreateButton();
         disableRecipeButton();
         removeBtn1.visible = false;
         removeBtn2.visible = false;
         if(addBtn1 != null)
         {
            addBtn1.visible = false;
         }
         if(addBtn2 != null)
         {
            addBtn2.visible = false;
         }
         var _loc2_:Boolean = false;
         if(forgeTile == null)
         {
            _loc5_ = 0;
            while(_loc5_ < Combinations.craftCombinations.length)
            {
               _loc6_ = Combinations.craftCombinations[_loc5_];
               _loc7_ = _loc6_[1][0][0];
               _loc8_ = _loc6_[1][0][1];
               _loc9_ = _loc6_[1][1][0];
               _loc10_ = _loc6_[1][1][1];
               if(slot1 == _loc7_ && slot2 == _loc9_ && slot1Amt == _loc8_ && slot2Amt == _loc10_ || slot1 == _loc9_ && slot2 == _loc7_ && slot1Amt == _loc10_ && slot2Amt == _loc8_)
               {
                  _loc2_ = true;
                  _loc3_ = Combinations.craftCombinations[_loc5_][0][0];
                  _loc4_ = int(Combinations.craftCombinations[_loc5_][0][1]);
                  break;
               }
               _loc5_++;
            }
         }
         else if(slot1 == forgeTile.forgeItem1 && slot2 == forgeTile.forgeItem2 && slot1Amt == forgeTile.forgeItem1Amt && slot2Amt == forgeTile.forgeItem2Amt)
         {
            _loc2_ = true;
            _loc3_ = forgeTile.forgeCraftedItem;
            _loc4_ = 1;
         }
         if(_loc2_ && Inventory.isInventoryFull(_loc3_))
         {
            AlertBox.addAlert(Interface.MC,250,"Your inventory is full.",AlertBox.removeAlert);
            enableCreateButton();
            enableRecipeButton();
            removeBtn1.visible = true;
            removeBtn2.visible = true;
            if(addBtn1 != null)
            {
               addBtn1.visible = true;
            }
            if(addBtn2 != null)
            {
               addBtn2.visible = true;
            }
            return;
         }
         craftAnimation(_loc3_,_loc4_);
      }
      
      private static function craftAnimation(param1:Object, param2:int) : *
      {
         if(Sounds.musicOn)
         {
            Sounds.fadeMusic(Sounds.curMusic,false,0.05,4);
         }
         if(param1 == null)
         {
            setTimeout(Sounds.playSound,800,Sounds.SFXCraftingFailure);
         }
         else
         {
            setTimeout(Sounds.playSound,800,Sounds.SFXCraftingSuccess);
         }
         var _loc3_:* = Global.fullScreenOverlay(nightOverlay);
         Interface.MC.addChildAt(_loc3_,Interface.MC.getChildIndex(Crafting.MC));
         _loc3_.alpha = 0;
         new TweenMax(_loc3_,1,{
            "alpha":0.5,
            "ease":Strong.easeOut
         });
         var _loc4_:uint = 160;
         var _loc5_:uint = 50;
         var _loc6_:* = slot1MC.x;
         var _loc7_:* = slot1MC.y;
         new TweenMax(slot1MC,1.5,{
            "x":_loc6_ + 40,
            "y":_loc7_,
            "delay":0.5,
            "bezierThrough":[{
               "x":_loc6_ - _loc4_,
               "y":_loc7_ + _loc5_
            },{
               "x":_loc6_ - _loc4_,
               "y":_loc7_ - _loc5_
            }],
            "ease":Linear.easeNone
         });
         var _loc8_:* = slot2MC.x;
         var _loc9_:* = slot2MC.y;
         new TweenMax(slot2MC,1.5,{
            "x":_loc8_ - 40,
            "y":_loc9_,
            "delay":0.5,
            "bezierThrough":[{
               "x":_loc8_ + _loc4_,
               "y":_loc9_ + _loc5_
            },{
               "x":_loc8_ + _loc4_,
               "y":_loc9_ - _loc5_
            }],
            "onComplete":endCraftAnimation,
            "onCompleteParams":[param1,param2,_loc3_],
            "ease":Linear.easeNone
         });
      }
      
      private static function endCraftAnimation(param1:Object, param2:int, param3:MovieClip) : *
      {
         if(param3 != null && param3.parent != null)
         {
            param3.parent.removeChild(param3);
         }
         if(!craftOpen || slot1MC == null || slot2MC == null)
         {
            if(Sounds.musicOn)
            {
               Sounds.fadeMusic(Sounds.curMusic,true,1,2);
            }
            return;
         }
         var _loc4_:* = Global.fullScreenOverlay(whiteOverlay);
         Interface.MC.addChild(_loc4_);
         _loc4_.alpha = 0;
         new TweenMax(_loc4_,0.3,{
            "alpha":1,
            "ease":Strong.easeOut
         });
         slot1MC.visible = false;
         slot2MC.visible = false;
         Shake.shakeScreen(Crafting.MC);
         new TweenMax(_loc4_,2.5,{
            "alpha":0,
            "delay":0.3,
            "ease":Strong.easeIn,
            "onComplete":showCreateMessage,
            "onCompleteParams":[param1,param2,_loc4_]
         });
      }
      
      private static function showCreateMessage(param1:Object, param2:int, param3:MovieClip) : *
      {
         if(param3 != null && param3.parent != null)
         {
            param3.parent.removeChild(param3);
         }
         if(!craftOpen || slot1MC == null || slot2MC == null)
         {
            if(Sounds.musicOn)
            {
               Sounds.fadeMusic(Sounds.curMusic,true,1,2);
            }
            return;
         }
         enableCreateButton();
         enableRecipeButton();
         if(removeBtn1 != null)
         {
            removeBtn1.visible = true;
         }
         if(removeBtn2 != null)
         {
            removeBtn2.visible = true;
         }
         if(addBtn1 != null && Crafting.slot1InvSlot != null && Crafting.slot1InvSlot.amtTxt != null && Number(Crafting.slot1InvSlot.amtTxt.txtAmt.text) > 0)
         {
            addBtn1.visible = true;
         }
         if(addBtn2 != null && Crafting.slot2InvSlot != null && Crafting.slot2InvSlot.amtTxt != null && Number(Crafting.slot2InvSlot.amtTxt.txtAmt.text) > 0)
         {
            addBtn2.visible = true;
         }
         if(param1 == null)
         {
            slot1MC.visible = true;
            slot2MC.visible = true;
            AlertBox.addAlert(Interface.MC,250,"Nothing was created.",null,null,false,true);
            TweenMax.delayedCall(1.25,Crafting.removeUnsuccessfulAlert);
            slot1MC.x = slot1MC.slot.x + 15;
            slot1MC.y = slot1MC.slot.y + 15;
            slot2MC.x = slot2MC.slot.x + 15;
            slot2MC.y = slot2MC.slot.y + 15;
         }
         else
         {
            showSuccessAlert(param1,param2);
         }
      }
      
      private static function showSuccessAlert(param1:Object, param2:int) : *
      {
         var _loc3_:* = Global.fullScreenOverlay(nightOverlay);
         Interface.MC.addChild(_loc3_);
         _loc3_.alpha = 0.5;
         successOverlay = _loc3_;
         var _loc4_:* = new intGameCraftingSuccessBG();
         Interface.MC.addChild(_loc4_);
         successBox = _loc4_;
         _loc4_.x = 236 + (Main.stageRef.stageWidth - 720) / 2;
         _loc4_.y = 190;
         var _loc5_:* = new param1.itemIco();
         _loc4_.addChild(_loc5_);
         _loc5_.x = 115;
         _loc5_.y = 47;
         if(param2 > 1)
         {
            _loc4_.amtTxt.text = "x " + param2;
         }
         else
         {
            _loc4_.amtTxt.visible = false;
         }
         _loc4_.nameTxt.text = param1.itemName;
         var _loc6_:* = new intGameBtn();
         _loc4_.addChild(_loc6_);
         _loc6_.name = "OK";
         _loc6_.x = 75;
         _loc6_.y = 93;
         _loc6_.btnName.text = "OK";
         _loc6_.mouseChildren = false;
         _loc6_.itemObj = param1;
         _loc6_.itemAmt = param2;
         _loc6_.alertMC = _loc4_;
         _loc6_.alertOverlay = _loc3_;
         _loc6_.addEventListener(MouseEvent.ROLL_OVER,Global.btnRollOver,false,0,true);
         _loc6_.addEventListener(MouseEvent.ROLL_OUT,Global.btnRollOut,false,0,true);
         _loc6_.addEventListener(MouseEvent.MOUSE_UP,addCreatedItem,false,0,true);
         _loc6_.addEventListener(MouseEvent.MOUSE_UP,Global.buttonClickSound,false,0,true);
         _loc4_.alpha = 0;
         new TweenMax(_loc4_,0.5,{
            "alpha":1,
            "ease":Strong.easeOut
         });
         if(removeBtn1 != null && removeBtn1.parent != null)
         {
            removeBtn1.parent.removeChild(removeBtn1);
         }
         removeBtn1 = null;
         if(removeBtn2 != null && removeBtn2.parent != null)
         {
            removeBtn2.parent.removeChild(removeBtn2);
         }
         removeBtn2 = null;
         if(addBtn1 != null && addBtn1.parent != null)
         {
            addBtn1.parent.removeChild(addBtn1);
         }
         addBtn1 = null;
         if(addBtn2 != null && addBtn2.parent != null)
         {
            addBtn2.parent.removeChild(addBtn2);
         }
         addBtn2 = null;
      }
      
      private static function addCreatedItem(param1:MouseEvent) : *
      {
         var _loc7_:uint = 0;
         addToRecipeBook(param1.target.itemObj);
         if(Sounds.musicOn)
         {
            Sounds.fadeMusic(Sounds.curMusic,true,1,2);
         }
         var _loc2_:* = param1.target.alertMC;
         var _loc3_:* = param1.target.alertOverlay;
         var _loc4_:* = param1.target.itemAmt;
         if(_loc4_ > 1)
         {
            _loc7_ = 0;
            while(_loc7_ < _loc4_)
            {
               Inventory.addItemToInventory(param1.target.itemObj);
               _loc7_++;
            }
         }
         else
         {
            Inventory.addItemToInventory(param1.target.itemObj);
         }
         _loc2_.parent.removeChild(_loc2_);
         _loc3_.parent.removeChild(_loc3_);
         successOverlay = null;
         successBox = null;
         MC.removeChild(slot1MC);
         MC.removeChild(slot2MC);
         var _loc5_:uint = 0;
         while(_loc5_ < slot1Amt)
         {
            if(slot1.itemCategory == 0 && Equipment.isItemEquipped(slot1))
            {
               Equipment.unequipItem(slot1);
               HeroInfo.Obj.equip();
            }
            Inventory.removeItemFromInventory(slot1,false);
            _loc5_++;
         }
         var _loc6_:uint = 0;
         while(_loc6_ < slot2Amt)
         {
            if(slot2.itemCategory == 0 && Equipment.isItemEquipped(slot2))
            {
               Equipment.unequipItem(slot2);
               HeroInfo.Obj.equip();
            }
            Inventory.removeItemFromInventory(slot2,false);
            _loc6_++;
         }
         resetSlots();
         if(forgeTile != null)
         {
            forgeTile.destroyForge();
            closeInterface();
         }
         Inventory.showInterface();
         checkCraftQuest(param1.target.itemObj);
      }
      
      private static function addToRecipeBook(param1:Object) : void
      {
         var _loc2_:Boolean = false;
         var _loc3_:uint = 0;
         while(_loc3_ < HeroInfo.itemsCrafted.length)
         {
            if(HeroInfo.itemsCrafted[_loc3_] == param1)
            {
               _loc2_ = true;
               break;
            }
            _loc3_++;
         }
         if(!_loc2_)
         {
            HeroInfo.itemsCrafted.push(param1);
            if(HeroInfo.itemsCrafted.length == 1)
            {
               AGI.steamAchievement("ACH_FIRST_CRAFT");
            }
            else if(HeroInfo.itemsCrafted.length == 10)
            {
               AGI.steamAchievement("ACH_RECIPES_10");
            }
         }
      }
      
      private static function checkCraftQuest(param1:Object) : *
      {
         var _loc2_:uint = 0;
         while(_loc2_ < HeroInfo.curQuests.length)
         {
            if(HeroInfo.curQuests[_loc2_][0].questType == 2 && HeroInfo.curQuests[_loc2_][2] == false && HeroInfo.curQuests[_loc2_][0].questCraft[0][0] == param1)
            {
               Quest.showQuestComplete(_loc2_);
            }
            _loc2_++;
         }
      }
      
      public static function removeUnsuccessfulAlert(param1:MouseEvent = null) : *
      {
         if(Sounds.musicOn)
         {
            Sounds.fadeMusic(Sounds.curMusic,true,1,2);
         }
         if(AlertBox.MC != null && AlertBox.MC.parent != null)
         {
            AlertBox.MC.parent.removeChild(AlertBox.MC);
         }
         if(AlertBox.alertOverlay != null && AlertBox.alertOverlay.parent != null)
         {
            AlertBox.alertOverlay.parent.removeChild(AlertBox.alertOverlay);
         }
      }
      
      private static function addForgeItems() : *
      {
         var _loc1_:* = MC.getChildByName("slotBG" + 0);
         var _loc2_:* = new forgeTile.forgeItem1.itemIco();
         MC.addChild(_loc2_);
         _loc2_.x = _loc1_.x + 15;
         _loc2_.y = _loc1_.y + 15;
         var _loc3_:* = MC.getChildByName("slotBG" + 1);
         var _loc4_:* = new forgeTile.forgeItem2.itemIco();
         MC.addChild(_loc4_);
         _loc4_.x = _loc3_.x + 15;
         _loc4_.y = _loc3_.y + 15;
         new TweenMax(_loc2_,0.1,{
            "colorTransform":{
               "tint":16777215,
               "tintAmount":1
            },
            "alpha":0.3
         });
         new TweenMax(_loc4_,0.1,{
            "colorTransform":{
               "tint":16777215,
               "tintAmount":1
            },
            "alpha":0.3
         });
      }
      
      private static function addCloseBtn() : *
      {
         var _loc1_:Number = MC.width;
         closeBtn = new btnCloseX();
         MC.addChild(closeBtn);
         closeBtn.name = "closeBtn";
         closeBtn.x = _loc1_ - closeBtn.width - 30;
         closeBtn.y = 7;
         closeBtn.addEventListener(MouseEvent.ROLL_OVER,Global.btnRollOver,false,0,true);
         closeBtn.addEventListener(MouseEvent.ROLL_OUT,Global.btnRollOut,false,0,true);
         closeBtn.addEventListener(MouseEvent.MOUSE_UP,closeInterface,false,0,true);
         closeBtn.addEventListener(MouseEvent.MOUSE_UP,Global.buttonClickSound,false,0,true);
      }
      
      public static function removeSuccessAlert() : *
      {
         if(successOverlay != null && successOverlay.parent != null)
         {
            successOverlay.parent.removeChild(successOverlay);
         }
         successOverlay = null;
         if(successBox != null && successBox.parent != null)
         {
            successBox.parent.removeChild(successBox);
         }
         successBox = null;
      }
      
      public static function closeInterface(param1:MouseEvent = null) : *
      {
         removeSuccessAlert();
         resetSlots();
         Inventory.showInterface();
         Crafting.craftOpen = false;
         Interface.MC.removeChild(MC);
         Inventory.enableCraftBtn();
         new TweenMax(Inventory.MC,1,{
            "x":180 + (Main.stageRef.stageWidth - 720) / 2,
            "ease":Strong.easeOut,
            "onComplete":Inventory.showInterface
         });
      }
      
      public static function resetSlots() : *
      {
         slot1 = null;
         slot1MC = null;
         slot1Amt = 1;
         slot1InvSlot = null;
         slot2 = null;
         slot2MC = null;
         slot2Amt = 1;
         slot2InvSlot = null;
         if(removeBtn1 != null && removeBtn1.parent != null)
         {
            removeBtn1.parent.removeChild(removeBtn1);
         }
         removeBtn1 = null;
         if(removeBtn2 != null && removeBtn2.parent != null)
         {
            removeBtn2.parent.removeChild(removeBtn2);
         }
         removeBtn2 = null;
         if(addBtn1 != null && addBtn1.parent != null)
         {
            addBtn1.parent.removeChild(addBtn1);
         }
         addBtn1 = null;
         if(addBtn2 != null && addBtn2.parent != null)
         {
            addBtn2.parent.removeChild(addBtn2);
         }
         addBtn2 = null;
      }
   }
}

