package Interfaces
{
   import com.greensock.TweenMax;
   import com.greensock.easing.*;
   import flash.display.GradientType;
   import flash.display.MovieClip;
   import flash.display.Shape;
   import flash.events.MouseEvent;
   import flash.filters.DropShadowFilter;
   import flash.geom.Matrix;
   
   public class AlertBox
   {
      
      public static var alertOverlay:MovieClip;
      
      public static var MC:MovieClip;
      
      public function AlertBox()
      {
         super();
      }
      
      public static function addAlert(param1:MovieClip, param2:Number, param3:String, param4:Function, param5:Array = null, param6:Boolean = false, param7:Boolean = false) : *
      {
         var _loc8_:* = undefined;
         if(param1.getChildByName("txtBox") == null)
         {
            alertOverlay = Global.fullScreenOverlay(nightOverlay);
            param1.addChild(alertOverlay);
            alertOverlay.x = -param1.x;
            alertOverlay.alpha = 0.5;
            MC = new MovieClip();
            param1.addChild(MC);
            MC.name = "txtBox";
            _loc8_ = new txtBox_alert();
            MC.addChild(_loc8_);
            MC.y = param2;
            MC.x = Math.round((Main.stageRef.stageWidth - _loc8_.width) / 2) + _loc8_.width / 2 - param1.x;
            TxtBox.addText(MC,_loc8_,param3,65,"0x2f2a27",true);
            _loc8_.height += 40;
            MC.getChildByName("txtMC").y = 0 - MC.getChildByName("txtMC").height / 2 - 20;
            if(param7)
            {
               MC.removeChild(_loc8_);
               addFixedParchment(MC,330,150);
            }
            if(param6 == true)
            {
               addOKButton(MC,null);
            }
            else if(param4 != null)
            {
               if(param5 == null)
               {
                  addOKButton(MC,param4);
               }
               else
               {
                  addYesButton(MC,param4,param5);
                  addCancelButton(MC);
                  if(param7)
                  {
                     MC.getChildByName("yesBtn").y = 40;
                     MC.getChildByName("cancelBtn").y = 40;
                  }
               }
            }
            else
            {
               MC.getChildByName("txtMC").y = MC.getChildByName("txtMC").y + 20;
            }
            MC.alpha = 0;
            new TweenMax(MC,0.5,{
               "alpha":1,
               "ease":Strong.easeOut
            });
         }
      }
      
      private static function addFixedParchment(param1:MovieClip, param2:Number, param3:Number) : void
      {
         var _loc4_:Shape = new Shape();
         var _loc5_:Matrix = new Matrix();
         _loc5_.createGradientBox(param2,param3,Math.PI / 2,0 - param2 / 2,0 - param3 / 2);
         _loc4_.graphics.lineStyle(2,3879727,1,true);
         _loc4_.graphics.beginGradientFill(GradientType.LINEAR,[15985362,14667690],[1,1],[0,255],_loc5_);
         _loc4_.graphics.drawRoundRect(0 - param2 / 2,0 - param3 / 2,param2,param3,14,14);
         _loc4_.graphics.endFill();
         _loc4_.filters = [new DropShadowFilter(5,90,0,0.5,8,8,1,2)];
         param1.addChildAt(_loc4_,0);
      }
      
      private static function addYesButton(param1:MovieClip, param2:Function, param3:Array = null) : *
      {
         var _loc4_:* = new intGameBtn();
         param1.addChild(_loc4_);
         _loc4_.name = "yesBtn";
         _loc4_.x = 0 + _loc4_.width / 4;
         _loc4_.y = Math.round(param1.height - 110);
         _loc4_.btnName.text = "Yes";
         _loc4_.mouseChildren = false;
         _loc4_.funcParams = param3;
         _loc4_.addEventListener(MouseEvent.ROLL_OVER,Global.btnRollOver,false,0,true);
         _loc4_.addEventListener(MouseEvent.ROLL_OUT,Global.btnRollOut,false,0,true);
         _loc4_.addEventListener(MouseEvent.MOUSE_UP,param2,false,0,true);
         _loc4_.addEventListener(MouseEvent.MOUSE_UP,Global.buttonClickSound,false,0,true);
      }
      
      private static function addCancelButton(param1:MovieClip) : *
      {
         var _loc2_:* = new intGameBtn();
         param1.addChild(_loc2_);
         _loc2_.name = "cancelBtn";
         _loc2_.x = 0 - _loc2_.width;
         _loc2_.y = Math.round(param1.height - 110);
         _loc2_.btnName.text = "Cancel";
         _loc2_.mouseChildren = false;
         _loc2_.addEventListener(MouseEvent.ROLL_OVER,Global.btnRollOver,false,0,true);
         _loc2_.addEventListener(MouseEvent.ROLL_OUT,Global.btnRollOut,false,0,true);
         _loc2_.addEventListener(MouseEvent.MOUSE_UP,removeAlert,false,0,true);
         _loc2_.addEventListener(MouseEvent.MOUSE_UP,Global.buttonClickSound,false,0,true);
      }
      
      private static function addOKButton(param1:MovieClip, param2:Function) : *
      {
         var _loc3_:* = new intGameBtn();
         param1.addChild(_loc3_);
         _loc3_.name = "OK";
         _loc3_.x = Math.round(0 - _loc3_.width / 2);
         _loc3_.y = Math.round(param1.height - 110);
         _loc3_.btnName.text = "OK";
         _loc3_.mouseChildren = false;
         _loc3_.addEventListener(MouseEvent.ROLL_OVER,Global.btnRollOver,false,0,true);
         _loc3_.addEventListener(MouseEvent.ROLL_OUT,Global.btnRollOut,false,0,true);
         if(param2 == null)
         {
            _loc3_.addEventListener(MouseEvent.MOUSE_UP,removeAlert,false,0,true);
         }
         else
         {
            _loc3_.addEventListener(MouseEvent.MOUSE_UP,param2,false,0,true);
         }
         _loc3_.addEventListener(MouseEvent.MOUSE_UP,Global.buttonClickSound,false,0,true);
      }
      
      public static function removeAlert(param1:MouseEvent = null) : *
      {
         MC.parent.removeChild(MC);
         alertOverlay.parent.removeChild(alertOverlay);
      }
   }
}

