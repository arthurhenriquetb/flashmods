package
{
   import Accessories.*;
   import Crafting.Combinations;
   import Interfaces.Dialogue;
   import Interfaces.InGame;
   import Interfaces.RecipeBook;
   import Interfaces.Settings;
   import flash.display.BitmapData;
   import flash.display.DisplayObject;
   import flash.display.MovieClip;
   import flash.display.Stage;
   import flash.display.StageQuality;
   import flash.display.StageScaleMode;
   import flash.events.Event;
   import flash.events.KeyboardEvent;
   import flash.external.ExternalInterface;
   import flash.geom.Matrix;
   import flash.geom.Rectangle;
   import flash.text.TextField;
   import flash.utils.getQualifiedClassName;
   import flash.events.MouseEvent;
   import flash.display.InteractiveObject;
   import flash.display.DisplayObjectContainer;
   import Interfaces.*;
   import Spells.*;
   import Accessories.*;
   
   [SWF(width="944",height="531",backgroundColor="#ffffff",frameRate="30")]
   public class Main extends MovieClip
   {
      
      public static var MC:MovieClip;
      
      public static var stageRef:Stage;
      
      public static var timelineRef:*;
      
      public static var introBlackBG:MovieClip;
      
      public static var stageWidthOrig:uint;
      
      public static var stageHeightOrig:uint;
      
      public static var cellanNavSelection:Object;
      
      public static var versionNum:String = "1.30";
      
      public static var editorOpen:Boolean = false;
      
      private static var deckWindowLaid:DisplayObject = null;
      
      private static var deckKeepTitle:DisplayObject = null;
      
      private static var deckKeepTitleY:Number = 0;
      
      private static var deckKeepClose:DisplayObject = null;
      
      private static var deckKeepCloseX:Number = 0;
      
      private static var deckKeepCloseY:Number = 0;
      
      public function Main()
      {
         super();
         addFrameScript(0,this.frame1,2,this.frame3,3,this.frame4);
         stageRef = stage;
         timelineRef = this;
         stageWidthOrig = stage.stageWidth;
         stageHeightOrig = stage.stageHeight;
         stage.quality = StageQuality.HIGH;
         stage.scaleMode = StageScaleMode.SHOW_ALL;
         stage.addEventListener(Event.DEACTIVATE,Main.onShellBlur);
         stage.addEventListener(KeyboardEvent.KEY_DOWN,Main.onKeyDown,false,100);
         stage.addEventListener(Event.EXIT_FRAME,Main.windowLayoutFrame);

         MC = new MovieClip();
         addChild(MC);
         Preloader.init();
         AGI.init();
      }
      
      public static function onShellBlur(param1:Event = null) : *
      {
         if(HeroInfo.Obj != null && Interface.MC != null && !Game.isPaused && !Dialogue.dialogueOpen)
         {
            Settings.showInterface();
         }
      }
      
      public static function onKeyDown(param1:KeyboardEvent) : *
      {
         var _loc4_:* = param1.keyCode;
         if(_loc4_ == 32)
         {
            if(Main.timelineRef.currentFrame == 3)
            {
               param1.preventDefault();
               param1.stopImmediatePropagation();
               Main.timelineRef.gotoAndStop(4);
               return;
            }
         }
         var _loc18_:Stage = Main.stageRef;
         loop3:
         while(true)
         {
            if(_loc4_ != 27)
            {
               if(_loc18_.focus is TextField)
               {
                  if(_loc18_.focus.type == "input")
                  {
                     break;
                  }
               }
            }
            if(!Main.editorOpen)
            {
               if(_loc4_ == 27)
               {
                  var _loc5_:* = AlertBox.MC;
                  if(_loc5_)
                  {
                     if(_loc18_.contains(_loc5_))
                     {
                        var _loc8_:* = _loc5_.getChildByName("cancelBtn");
                        if(_loc8_)
                        {
                           _loc8_.dispatchEvent(new MouseEvent(MouseEvent.MOUSE_UP,false));
                           Main.cellanNavSelection = null;
                           param1.preventDefault();
                           param1.stopImmediatePropagation();
                           return;
                        }
                        _loc8_ = _loc5_.getChildByName("OK");
                        if(_loc8_)
                        {
                           _loc8_.dispatchEvent(new MouseEvent(MouseEvent.MOUSE_UP,false));
                        }
                        Main.cellanNavSelection = null;
                        param1.preventDefault();
                        param1.stopImmediatePropagation();
                        return;
                     }
                  }
                  _loc5_ = RecipeBook.MC;
                  if(_loc5_)
                  {
                     if(_loc18_.contains(_loc5_))
                     {
                        _loc8_ = RecipeBook.BG.getChildByName("Back");
                        if(_loc8_)
                        {
                           _loc8_.dispatchEvent(new MouseEvent(MouseEvent.MOUSE_UP,false));
                           Main.cellanNavSelection = null;
                           param1.preventDefault();
                           param1.stopImmediatePropagation();
                           return;
                        }
                        RecipeBook.closeInterface();
                        Main.cellanNavSelection = null;
                        param1.preventDefault();
                        param1.stopImmediatePropagation();
                        return;
                     }
                  }
                  _loc5_ = Crafting.successBox;
                  if(_loc5_)
                  {
                     if(_loc18_.contains(_loc5_))
                     {
                        _loc8_ = _loc5_.getChildByName("OK");
                        if(_loc8_)
                        {
                           _loc8_.dispatchEvent(new MouseEvent(MouseEvent.MOUSE_UP,false));
                        }
                        Main.cellanNavSelection = null;
                        param1.preventDefault();
                        param1.stopImmediatePropagation();
                        return;
                     }
                  }
                  _loc5_ = Store.confirmBG;
                  if(_loc5_)
                  {
                     if(_loc18_.contains(_loc5_))
                     {
                        Store.closeConfirm();
                        Main.cellanNavSelection = null;
                        param1.preventDefault();
                        param1.stopImmediatePropagation();
                        return;
                     }
                  }
                  _loc5_ = TitleScreen.nameCharMC;
                  if(_loc5_)
                  {
                     if(_loc18_.contains(_loc5_))
                     {
                        TitleScreen.closeNameInt();
                        Main.cellanNavSelection = null;
                        param1.preventDefault();
                        param1.stopImmediatePropagation();
                        return;
                     }
                  }
                  if(Inventory.itemMenuOpen)
                  {
                     _loc5_ = Inventory.BG;
                     if(_loc5_)
                     {
                        if(_loc18_.contains(_loc5_))
                        {
                           _loc8_ = _loc5_.getChildByName("slotMenu");
                           if(_loc8_)
                           {
                              _loc8_ = _loc8_.getChildAt(_loc8_.numChildren - 1);
                              _loc8_.dispatchEvent(new MouseEvent(MouseEvent.MOUSE_UP,false));
                              param1.preventDefault();
                              param1.stopImmediatePropagation();
                              return;
                           }
                        }
                     }
                  }
                  if(Crafting.craftOpen)
                  {
                     _loc5_ = Crafting.MC;
                     if(_loc5_)
                     {
                        if(_loc18_.contains(_loc5_))
                        {
                           Crafting.closeInterface();
                           Main.cellanNavSelection = null;
                           param1.preventDefault();
                           param1.stopImmediatePropagation();
                           return;
                        }
                     }
                  }
                  _loc5_ = TitleLoad.MC;
                  if(_loc5_)
                  {
                     if(_loc18_.contains(_loc5_))
                     {
                        TitleLoad.closeInterface();
                        Main.cellanNavSelection = null;
                        param1.preventDefault();
                        param1.stopImmediatePropagation();
                        return;
                     }
                  }
                  _loc5_ = Save.MC;
                  if(_loc5_)
                  {
                     if(_loc18_.contains(_loc5_))
                     {
                        Save.closeInterface();
                        Main.cellanNavSelection = null;
                        param1.preventDefault();
                        param1.stopImmediatePropagation();
                        return;
                     }
                  }
                  _loc5_ = Teleport.MC;
                  if(_loc5_)
                  {
                     if(_loc18_.contains(_loc5_))
                     {
                        Teleport.closeTeleport();
                        Main.cellanNavSelection = null;
                        param1.preventDefault();
                        param1.stopImmediatePropagation();
                        return;
                     }
                  }
                  _loc5_ = InGame.MC;
                  if(_loc5_)
                  {
                     if(_loc18_.contains(_loc5_))
                     {
                        InGame.closeInterface();
                        Main.cellanNavSelection = null;
                        param1.preventDefault();
                        param1.stopImmediatePropagation();
                        return;
                     }
                  }
                  break;
               }
               if(_loc4_ == 32)
               {
                  _loc5_ = Dialogue.MC;
                  if(_loc5_)
                  {
                     if(_loc18_.contains(_loc5_))
                     {
                        if(Dialogue.dialogueOpen)
                        {
                           Dialogue.checkForSegment();
                           Main.cellanNavSelection = null;
                           param1.preventDefault();
                           param1.stopImmediatePropagation();
                           return;
                        }
                     }
                  }
               }
               if(_loc4_ == 73)
               {
                  _loc5_ = Inventory.MC;
                  if(_loc5_)
                  {
                     if(_loc18_.contains(_loc5_))
                     {
                        InGame.closeInterface();
                        Main.cellanNavSelection = null;
                        param1.preventDefault();
                        param1.stopImmediatePropagation();
                        return;
                     }
                  }
               }
               if(_loc4_ == 67)
               {
                  _loc5_ = Stats.MC;
                  if(_loc5_)
                  {
                     if(_loc18_.contains(_loc5_))
                     {
                        InGame.closeInterface();
                        Main.cellanNavSelection = null;
                        param1.preventDefault();
                        param1.stopImmediatePropagation();
                        return;
                     }
                  }
               }
               if(_loc4_ == 81)
               {
                  _loc5_ = ActiveQuests.MC;
                  if(_loc5_)
                  {
                     if(_loc18_.contains(_loc5_))
                     {
                        InGame.closeInterface();
                        Main.cellanNavSelection = null;
                        param1.preventDefault();
                        param1.stopImmediatePropagation();
                        return;
                     }
                  }
               }
               if(_loc4_ == 75)
               {
                  _loc5_ = Skills.MC;
                  if(_loc5_)
                  {
                     if(_loc18_.contains(_loc5_))
                     {
                        InGame.closeInterface();
                        Main.cellanNavSelection = null;
                        param1.preventDefault();
                        param1.stopImmediatePropagation();
                        return;
                     }
                  }
               }
               if(_loc4_ == 80)
               {
                  _loc5_ = EggStatus.MC;
                  if(_loc5_)
                  {
                     if(_loc18_.contains(_loc5_))
                     {
                        InGame.closeInterface();
                        Main.cellanNavSelection = null;
                        param1.preventDefault();
                        param1.stopImmediatePropagation();
                        return;
                     }
                  }
               }
               if(_loc4_ == 79)
               {
                  _loc5_ = Settings.MC;
                  if(_loc5_)
                  {
                     if(_loc18_.contains(_loc5_))
                     {
                        InGame.closeInterface();
                        Main.cellanNavSelection = null;
                        param1.preventDefault();
                        param1.stopImmediatePropagation();
                        return;
                     }
                  }
               }
               if(_loc4_ == 70)
               {
                  _loc5_ = Crafting.MC;
                  if(_loc5_)
                  {
                     if(_loc18_.contains(_loc5_))
                     {
                        Crafting.closeInterface();
                        Main.cellanNavSelection = null;
                        param1.preventDefault();
                        param1.stopImmediatePropagation();
                        return;
                     }
                  }
               }
               if(_loc4_ == 82)
               {
                  _loc5_ = RecipeBook.MC;
                  if(_loc5_)
                  {
                     if(_loc18_.contains(_loc5_))
                     {
                        RecipeBook.closeInterface();
                        Main.cellanNavSelection = null;
                        param1.preventDefault();
                        param1.stopImmediatePropagation();
                        return;
                     }
                  }
               }
               while(true)
               {
                  if(param1.shiftKey)
                  {
                     if(_loc4_ != 65)
                     {
                        if(_loc4_ != 68)
                        {
                           break;
                        }
                        var _loc19_:* = 5;
                     }
                     else
                     {
                        _loc19_ = 4;
                     }
                     _loc5_ = Inventory.MC;
                     if(_loc5_)
                     {
                        if(_loc18_.contains(_loc5_))
                        {
                           if(Inventory.curCategory == 0)
                           {
                              if(!Crafting.craftOpen)
                              {
                                 if(!Inventory.itemMenuOpen)
                                 {
                                    _loc8_ = Inventory.BG.getChildByName(_loc19_ != 4 ? "cellanNextPage" : "cellanPrevPage");
                                    if(_loc8_)
                                    {
                                       _loc8_.dispatchEvent(new MouseEvent(MouseEvent.MOUSE_UP,false));
                                       param1.preventDefault();
                                       param1.stopImmediatePropagation();
                                       return;
                                    }
                                 }
                              }
                           }
                        }
                     }
                  }
                  break;
               }
               if(!Game.isPaused)
               {
                  if(HeroInfo.Obj)
                  {
                     _loc5_ = Interface.MC;
                     if(_loc5_)
                     {
                        if(_loc18_.contains(_loc5_))
                        {
                           if(HeroInfo.Obj.HP > 0)
                           {
                              if(_loc4_ == 73)
                              {
                                 Inventory.showInterface();
                                 Main.cellanNavSelection = null;
                                 param1.preventDefault();
                                 param1.stopImmediatePropagation();
                                 return;
                              }
                              if(_loc4_ == 67)
                              {
                                 Stats.showInterface();
                                 Main.cellanNavSelection = null;
                                 param1.preventDefault();
                                 param1.stopImmediatePropagation();
                                 return;
                              }
                              if(_loc4_ == 81)
                              {
                                 ActiveQuests.showInterface();
                                 Main.cellanNavSelection = null;
                                 param1.preventDefault();
                                 param1.stopImmediatePropagation();
                                 return;
                              }
                              if(_loc4_ == 75)
                              {
                                 Skills.showInterface();
                                 Main.cellanNavSelection = null;
                                 param1.preventDefault();
                                 param1.stopImmediatePropagation();
                                 return;
                              }
                              if(_loc4_ == 80)
                              {
                                 EggStatus.showInterface();
                                 Main.cellanNavSelection = null;
                                 param1.preventDefault();
                                 param1.stopImmediatePropagation();
                                 return;
                              }
                              if(_loc4_ == 79)
                              {
                                 Settings.showInterface();
                                 Main.cellanNavSelection = null;
                                 param1.preventDefault();
                                 param1.stopImmediatePropagation();
                                 return;
                              }
                              if(_loc4_ == 70)
                              {
                                 Crafting.init();
                                 Main.cellanNavSelection = null;
                                 param1.preventDefault();
                                 param1.stopImmediatePropagation();
                                 return;
                              }
                              if(_loc4_ == 82)
                              {
                                 Crafting.init();
                                 RecipeBook.init();
                                 Main.cellanNavSelection = null;
                                 param1.preventDefault();
                                 param1.stopImmediatePropagation();
                                 return;
                              }
                           }
                        }
                     }
                  }
               }
               if(_loc4_ == 27)
               {
                  _loc5_ = TitleLoad.MC;
                  if(_loc5_)
                  {
                     if(_loc18_.contains(_loc5_))
                     {
                        TitleLoad.closeInterface();
                        Main.cellanNavSelection = null;
                        param1.stopImmediatePropagation();
                        return;
                     }
                  }
                  _loc5_ = Save.MC;
                  if(_loc5_)
                  {
                     if(_loc18_.contains(_loc5_))
                     {
                        Save.closeInterface();
                        Main.cellanNavSelection = null;
                        param1.stopImmediatePropagation();
                        return;
                     }
                  }
                  _loc5_ = Teleport.MC;
                  if(_loc5_)
                  {
                     if(_loc18_.contains(_loc5_))
                     {
                        Teleport.closeTeleport();
                        Main.cellanNavSelection = null;
                        param1.stopImmediatePropagation();
                        return;
                     }
                  }
                  break;
               }
               if(_loc4_ == 38)
               {
                  _loc4_ = 87;
               }
               if(_loc4_ == 40)
               {
                  _loc4_ = 83;
               }
               if(_loc4_ == 37)
               {
                  _loc4_ = 65;
               }
               if(_loc4_ == 39)
               {
                  _loc4_ = 68;
               }
               if(_loc4_ == 13)
               {
                  _loc4_ = 32;
               }
               if(_loc4_ != 87)
               {
                  if(_loc4_ != 83)
                  {
                     if(_loc4_ != 65)
                     {
                        if(_loc4_ != 68)
                        {
                           if(_loc4_ != 32)
                           {
                              break;
                           }
                        }
                     }
                  }
               }
               _loc5_ = null;
               _loc5_ = AlertBox.MC;
               while(true)
               {
                  if(_loc5_)
                  {
                     if(_loc18_.contains(_loc5_))
                     {
                        break;
                     }
                  }
                  _loc5_ = Crafting.successBox;
                  if(_loc5_)
                  {
                     if(_loc18_.contains(_loc5_))
                     {
                        break;
                     }
                  }
                  _loc5_ = TitleLoad.MC;
                  if(_loc5_)
                  {
                     if(_loc18_.contains(_loc5_))
                     {
                        break;
                     }
                  }
                  _loc5_ = Save.MC;
                  if(_loc5_)
                  {
                     if(_loc18_.contains(_loc5_))
                     {
                        break;
                     }
                  }
                  _loc5_ = Teleport.MC;
                  if(_loc5_)
                  {
                     if(_loc18_.contains(_loc5_))
                     {
                        break;
                     }
                  }
                  _loc5_ = Dialogue.MC;
                  if(_loc5_)
                  {
                     if(_loc18_.contains(_loc5_))
                     {
                        break;
                     }
                  }
                  _loc5_ = RecipeBook.MC;
                  if(_loc5_)
                  {
                     if(_loc18_.contains(_loc5_))
                     {
                        break;
                     }
                  }
                  _loc5_ = Store.confirmBG;
                  if(_loc5_)
                  {
                     if(_loc18_.contains(_loc5_))
                     {
                        break;
                     }
                  }
                  _loc5_ = TitleScreen.nameCharMC;
                  if(_loc5_)
                  {
                     if(_loc18_.contains(_loc5_))
                     {
                        break;
                     }
                  }
                  _loc5_ = Load.MC;
                  if(_loc5_)
                  {
                     if(_loc18_.contains(_loc5_))
                     {
                        break;
                     }
                  }
                  _loc5_ = InGame.MC;
                  if(_loc5_)
                  {
                     if(_loc18_.contains(_loc5_))
                     {
                        break;
                     }
                  }
                  _loc5_ = TitleScreen.MC;
                  if(_loc5_)
                  {
                     if(_loc18_.contains(_loc5_))
                     {
                        break;
                     }
                  }
                  break loop3;
               }
               if(Inventory.itemMenuOpen)
               {
                  if(_loc5_ == InGame.MC)
                  {
                     if(Inventory.BG)
                     {
                        _loc8_ = Inventory.BG.getChildByName("slotMenu");
                        if(_loc8_)
                        {
                           _loc5_ = _loc8_;
                        }
                     }
                  }
               }
               var _loc6_:Array = [_loc5_];
               var _loc7_:Array = [];
               if(_loc5_ == InGame.MC)
               {
                  if(Crafting.craftOpen)
                  {
                     _loc8_ = Crafting.MC;
                     if(_loc8_)
                     {
                        if(_loc18_.contains(_loc8_))
                        {
                           _loc6_.push(_loc8_);
                        }
                     }
                  }
               }
               while(_loc6_.length > 0)
               {
                  _loc8_ = _loc6_.pop();
                  if(_loc8_.visible)
                  {
                     if(_loc8_.alpha > 0)
                     {
                        if(_loc8_ is InteractiveObject)
                        {
                           if(_loc8_ is MovieClip)
                           {
                              if(_loc8_.cellanSlotArray)
                              {
                                 if(!_loc8_.hasEventListener(MouseEvent.ROLL_OVER))
                                 {
                                    continue;
                                 }
                              }
                           }
                           if(_loc8_.mouseEnabled && !(_loc8_ is MovieClip && _loc8_.enabled === false)
                              && (_loc8_.hasEventListener(MouseEvent.MOUSE_UP) || _loc8_.hasEventListener(MouseEvent.CLICK) || _loc8_.hasEventListener(MouseEvent.MOUSE_DOWN)))
                           {
                              _loc7_.push(_loc8_);
                           }
                        }
                        if(_loc8_ is DisplayObjectContainer)
                        {
                           if(_loc8_.mouseChildren)
                           {
                              var _loc9_:* = _loc8_.numChildren - 1;
                              while(_loc9_ >= 0)
                              {
                                 _loc6_.push(_loc8_.getChildAt(_loc9_));
                                 _loc9_--;
                              }
                           }
                        }
                     }
                  }
               }
               if(_loc7_.length > 0)
               {
                  var _loc10_:* = Main.cellanNavSelection;
                  if(_loc7_.indexOf(_loc10_) < 0)
                  {
                     _loc10_ = _loc7_[0];
                     Main.cellanNavSelection = _loc10_;
                     _loc10_.dispatchEvent(new MouseEvent(MouseEvent.ROLL_OVER,false));
                  }
                  if(_loc4_ == 32)
                  {
                     if(_loc10_.hasEventListener(MouseEvent.MOUSE_UP))
                     {
                        _loc19_ = MouseEvent.MOUSE_UP;
                        
                        _loc10_.dispatchEvent(new MouseEvent(_loc19_,false,false,30000,0,null,param1.ctrlKey,param1.altKey,param1.shiftKey));
                     }
                     else if(_loc10_.hasEventListener(MouseEvent.CLICK))
                     {
                        _loc19_ = MouseEvent.CLICK;
                        _loc10_.dispatchEvent(new MouseEvent(_loc19_,false,false,30000,0,null,param1.ctrlKey,param1.altKey,param1.shiftKey));
                     }
                     else if(_loc10_.hasEventListener(MouseEvent.MOUSE_DOWN))
                     {
                        _loc19_ = MouseEvent.MOUSE_DOWN;
                        _loc10_.dispatchEvent(new MouseEvent(_loc19_,false,false,30000,0,null,param1.ctrlKey,param1.altKey,param1.shiftKey));
                     }
                  }
                  else
                  {
                     var _loc12_:* = _loc10_.getBounds(_loc18_);
                     var _loc13_:* = _loc10_;
                     var _loc14_:Number = 30000 * 30000;
                     _loc9_ = 0;
                     for(; _loc9_ < _loc7_.length; _loc9_++)
                     {
                        _loc8_ = _loc7_[_loc9_];
                        if(_loc8_ != _loc10_)
                        {
                           if((_loc4_ == 65 || _loc4_ == 68) && _loc10_.parent == Inventory.BG && _loc10_.y == 30 && !(_loc8_.parent == Inventory.BG && _loc8_.y == 30)) continue;
                           var _loc11_:* = _loc8_.getBounds(_loc18_);
                           var dx:Number = _loc11_.x + _loc11_.width / 2 - (_loc12_.x + _loc12_.width / 2);
                           var dy:Number = _loc11_.y + _loc11_.height / 2 - (_loc12_.y + _loc12_.height / 2);
                           var forward:Number = _loc4_ == 65 ? -dx : (_loc4_ == 68 ? dx : (_loc4_ == 87 ? -dy : dy));
                           var side:Number = (_loc4_ == 65 || _loc4_ == 68) ? dy : dx;
                           if(forward > 1)
                           {
                              var score:Number = forward * forward + side * side * 4;
                              if(score < _loc14_) { _loc14_ = score; _loc13_ = _loc8_; }
                           }
                        }
                     }
                     if(_loc10_ != _loc13_)
                     {
                        _loc10_.dispatchEvent(new MouseEvent(MouseEvent.ROLL_OUT,false));
                     }
                     Main.cellanNavSelection = _loc13_;
                     _loc13_.dispatchEvent(new MouseEvent(MouseEvent.ROLL_OVER,false));
                  }
                  param1.preventDefault();
                  param1.stopImmediatePropagation();
                  return;
               }
            }
            break;
         }
         if(param1.keyCode == 27)
         {
            try
            {
               if(RecipeBook.MC != null && Interface.MC != null && Interface.MC.contains(RecipeBook.MC))
               {
                  RecipeBook.closeInterface();
               }
               else if(InGame.MC != null && Interface.MC != null && Interface.MC.contains(InGame.MC))
               {
                  InGame.closeInterface();
               }
            }
            catch(e:Error)
            {
            }
         }
      }
      
      public static function beginGame() : *
      {
         Sounds.init();
         Combinations.setCraftCombinations();
         TitleScreen.init();
      }
      
      private static function windowLayoutFrame(event:Event) : void
      {
         var win:MovieClip = InGame.MC;
         if(win != null && win.stage != null && Interface.MC != null && win.parent == Interface.MC && win != deckWindowLaid)
         {
            deckWindowLaid = win;
            deckWindowLayout(win);
         }
         else
         {
            deckWindowKeep();
         }
      }
      
      public static function deckWindowLayout(win:MovieClip) : void
      {
         var close:DisplayObject;
         var b:Rectangle;
         var hidden:Array;
         var i:int;
         var c:DisplayObject;
         var bmp:BitmapData;
         var top:int;
         var bottom:int;
         var y:int;
         var dark:int;
         var light:int;
         var f:Number;
         var p:uint;
         var lum:Number;
         var right:int;
         var row:int;
         var x:int;
         var ok:Boolean;
         var mid:Number;
         var cb:Rectangle;
         var vis:Rectangle;
         var cbmp:BitmapData;
         var room:Number;
         var k:Number;
         var inset:Number;
         var title:TextField = null;
         try
         {
            title = win["titleTxt"] as TextField;
         }
         catch(e:Error)
         {
            title = null;
         }
         if(title == null || getQualifiedClassName(win) == "tutorialNamePet")
         {
            return;
         }
         close = win.getChildByName("closeBtn");
         b = win.getBounds(win);
         if(b.width < 60 || b.height < 60 || b.width > 1600 || b.height > 1600)
         {
            return;
         }
         hidden = [];
         i = 0;
         while(i < win.numChildren)
         {
            c = win.getChildAt(i);
            if(c.visible && (c is TextField || c.name == "closeBtn" || c.name == "deckPadCap"))
            {
               c.visible = false;
               hidden.push(c);
            }
            i++;
         }
         bmp = new BitmapData(Math.ceil(b.width),Math.min(220,Math.ceil(b.height)),true,0);
         bmp.draw(win,new Matrix(1,0,0,1,-b.x,-b.y));
         for each(c in hidden)
         {
            c.visible = true;
         }
         top = -1;
         bottom = -1;
         y = 0;
         while(y < bmp.height && bottom < 0)
         {
            dark = 0;
            light = 0;
            for each(f in [0.35,0.5,0.65])
            {
               p = bmp.getPixel32(int(bmp.width * f),y);
               lum = (p >> 16 & 0xFF) * 0.3 + (p >> 8 & 0xFF) * 0.59 + (p & 0xFF) * 0.11;
               if(p >>> 24 > 200)
               {
                  if(lum < 120)
                  {
                     dark++;
                  }
                  else if(lum > 165)
                  {
                     light++;
                  }
               }
            }
            if(top < 0)
            {
               if(dark == 3)
               {
                  top = y;
               }
            }
            else if(light > 0 && y - top >= 12)
            {
               bottom = y;
            }
            y++;
         }
         right = -1;
         if(top >= 0 && bottom >= 0)
         {
            row = int((top + bottom) / 2);
            x = bmp.width - 1;
            while(x > bmp.width / 2 && right < 0)
            {
               if(bmp.getPixel32(x,row) >>> 24 > 200)
               {
                  right = x;
               }
               x--;
            }
         }
         bmp.dispose();
         ok = top >= 0 && bottom >= 0 && bottom - top >= 16 && bottom - top <= 140;
         try
         {
            ExternalInterface.call("console.log","[window] " + getQualifiedClassName(win) + " header " + top + "-" + bottom + " right " + right + " width " + Math.round(b.width) + (ok ? "" : " (left as is)"));
         }
         catch(e2:Error)
         {
         }
         if(!ok)
         {
            return;
         }
         mid = b.y + (top + bottom) / 2;
         title.y = Math.round(mid - title.height / 2);
         deckKeepTitle = title;
         deckKeepTitleY = title.y;
         deckKeepClose = null;
         if(close != null)
         {
            cb = close.getBounds(close);
            vis = null;
            if(cb.width >= 1 && cb.height >= 1 && cb.width < 200 && cb.height < 200)
            {
               cbmp = new BitmapData(Math.ceil(cb.width),Math.ceil(cb.height),true,0);
               cbmp.draw(close,new Matrix(1,0,0,1,-cb.x,-cb.y));
               vis = cbmp.getColorBoundsRect(4278190080,0,false);
               cbmp.dispose();
               vis.x += cb.x;
               vis.y += cb.y;
            }
            if(vis == null || vis.height < 4)
            {
               vis = cb;
            }
            room = Math.round((bottom - top) * 0.7);
            if(vis.height * close.scaleY > room && room > 10)
            {
               k = room / (vis.height * close.scaleY);
               close.scaleX *= k;
               close.scaleY *= k;
            }
            close.y = Math.round(mid - (vis.y + vis.height / 2) * close.scaleY);
            if(right > 0)
            {
               inset = Math.max(5,(bottom - top - vis.height * close.scaleY) / 2 + 3);
               close.x = Math.round(b.x + right - inset - (vis.x + vis.width) * close.scaleX);
            }
            deckKeepClose = close;
            deckKeepCloseX = close.x;
            deckKeepCloseY = close.y;
         }
      }
      
      public static function deckWindowKeep() : void
      {
         if(deckKeepTitle != null && deckKeepTitle.stage != null && deckKeepTitle.y != deckKeepTitleY)
         {
            deckKeepTitle.y = deckKeepTitleY;
         }
         if(deckKeepClose != null && deckKeepClose.stage != null && (deckKeepClose.x != deckKeepCloseX || deckKeepClose.y != deckKeepCloseY))
         {
            deckKeepClose.x = deckKeepCloseX;
            deckKeepClose.y = deckKeepCloseY;
         }
      }
      
      internal function frame1() : *
      {
         stage.showDefaultContextMenu = false;
         stop();
      }
      
      internal function frame3() : *
      {
         var _loc1_:int = 0;
         var _loc2_:Number = NaN;
         if(Main.introBlackBG == null)
         {
            Main.introBlackBG = new MovieClip();
            Main.introBlackBG.graphics.beginFill(0);
            Main.introBlackBG.graphics.drawRect(0,0,stage.stageWidth,stage.stageHeight);
            Main.introBlackBG.graphics.endFill();
            addChildAt(Main.introBlackBG,0);
            _loc2_ = (stage.stageWidth - 720) / 2;
            _loc1_ = 0;
            while(_loc1_ < numChildren)
            {
               if(getChildAt(_loc1_) != MC && getChildAt(_loc1_) != Main.introBlackBG)
               {
                  getChildAt(_loc1_).x = getChildAt(_loc1_).x + _loc2_;
               }
               _loc1_++;
            }
         }
      }
      
      internal function frame4() : *
      {
         if(Main.introBlackBG != null && contains(Main.introBlackBG))
         {
            removeChild(Main.introBlackBG);
            Main.introBlackBG = null;
         }
         Main.beginGame();
         stop();
      }
   }
}

