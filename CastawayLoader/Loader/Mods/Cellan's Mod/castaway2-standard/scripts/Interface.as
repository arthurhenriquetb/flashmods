package
{
   import Interfaces.*;
   import Spells.*;
   import com.greensock.TweenMax;
   import com.greensock.easing.*;
   import flash.display.*;
   import flash.events.Event;
   import flash.events.MouseEvent;
   import flash.external.ExternalInterface;
   import flash.geom.Rectangle;
   import flash.net.SharedObject;
   import flash.text.TextField;
   import flash.text.TextFormat;
   import flash.utils.getDefinitionByName;
   import flash.utils.getTimer;
   
   public class Interface extends MovieClip
   {
      
      public static var MC:MovieClip;
      
      public static var BG:MovieClip;
      
      private static var expSegmentTexture:BitmapData;
      
      public static var bottomMC:MovieClip;
      
      public static var pauseOverlay:MovieClip;
      
      public static var miniMapMC:MovieClip;
      
      private static var mapNameMC:MovieClip;
      
      public static var mapNameTimer:TweenMax;
      
      public static var enemyInfo:MovieClip;
      
      public static var heroStats:MovieClip;
      
      public static var rangedInfo:MovieClip;
      
      public static var petStats:MovieClip;
      
      public static var petAttackBtn:MovieClip;
      
      public static var petStopBtn:MovieClip;
      
      public static var petTempermentNextBtn:MovieClip;
      
      public static var petTempermentPrevBtn:MovieClip;
      
      public static var itemInfoMC:MovieClip;
      
      public static var itemAquiredMC:MovieClip;
      
      public static var itemInfoCurItem:Object;
      
      public static var notificationMC:MovieClip;
      
      public static var iconsMC:MovieClip;
      
      public static var attackIcons:Array;
      
      public static var attackCatBtns:MovieClip;
      
      public static var quickSlotBG:MovieClip;
      
      public static var upgradeNotification:MovieClip;
      
      private static var qualitySO:SharedObject;
      
      private static var qualityKnown:String;
      
      public static var hudScale:Number = 0.8;
      
      private static const BAR_HEIGHT:Number = 86;
      
      private static const EXP_SLOT_X:Array = [109,171.7,234,296.3,358.7,420.7,483,545,607.3,669.3,731.7,793.7,856,918.3,980.3];
      
      private static const EXP_SLOT_W:Number = 56.3;
      
      private static const EXP_METER_X:Number = 109;
      
      private static const EXP_METER_Y:Number = 77.5;
      
      private static const EXP_METER_H:Number = 4.5;
      
      private static const EXP_METER_W:Number = 927.6;
      
      public static var attackCat:uint = 1;
      
      private static var qualitySlow:int = 0;
      
      private static var qualityFrames:int = 0;
      
      private static var qualityStart:int = 0;
      
      private static var qualityWatching:Boolean = false;
      
      public function Interface()
      {
         super();
      }
      
      private static function qualityNow() : String
      {
         return Main.stageRef.quality.toUpperCase();
      }
      
      private static function qualityLog(param1:String) : void
      {
         if(ExternalInterface.available)
         {
            try
            {
               ExternalInterface.call("castawayPerfLog","[quality] " + param1);
            }
            catch(e:Error)
            {
            }
         }
      }
      
      private static function qualitySave(param1:String, param2:Boolean) : void
      {
         if(qualitySO == null)
         {
            return;
         }
         try
         {
            qualitySO.data.q = param1;
            qualitySO.data.manual = param2;
            qualitySO.flush();
         }
         catch(e:Error)
         {
         }
      }
      
      private static function qualityStored() : String
      {
         var q:String = qualitySO == null ? null : qualitySO.data.q as String;
         return q == "LOW" || q == "MEDIUM" || q == "HIGH" ? q : null;
      }
      
      private static function qualityRestore() : void
      {
         var q:String;
         if(qualityWatching)
         {
            return;
         }
         qualityWatching = true;
         try
         {
            qualitySO = SharedObject.getLocal("castawayQuality");
         }
         catch(e:Error)
         {
            qualitySO = null;
         }
         q = qualityStored();
         if(q != null)
         {
            Main.stageRef.quality = q.toLowerCase();
            qualityLog("restored " + q + (qualitySO.data.manual == true ? " (chosen in Settings)" : " (automatic)"));
         }
         qualityKnown = qualityNow();
         qualityStart = getTimer();
         Main.stageRef.addEventListener(Event.ENTER_FRAME,qualityFrame);
      }
      
      private static function qualityFrame(param1:Event) : void
      {
         var now:int = getTimer();
         var q:String = qualityNow();
         if(Game.isPaused || MC == null || MC.stage == null)
         {
            if(Game.isPaused && q != qualityKnown)
            {
               qualityKnown = q;
               qualitySave(q,true);
               qualitySlow = 0;
               qualityLog("chosen in Settings: " + q);
            }
            qualityFrames = 0;
            qualityStart = now;
            return;
         }
         if(q != qualityKnown)
         {
            var stored:String = qualityStored();
            if(stored != null && stored != q)
            {
               Main.stageRef.quality = stored.toLowerCase();
               q = qualityNow();
            }
            qualityKnown = q;
         }
         var _loc7_:int = int(qualityFrames + 1);
         qualityFrames = _loc7_;
         if(now - qualityStart < 3000)
         {
            return;
         }
         var fps:Number = qualityFrames * 1000 / (now - qualityStart);
         qualityFrames = 0;
         qualityStart = now;
         if(q == "LOW" || qualitySO == null || qualitySO.data.manual == true)
         {
            qualitySlow = 0;
            return;
         }
         qualitySlow = fps < 25 ? qualitySlow + 1 : 0;
         if(qualitySlow < 3)
         {
            return;
         }
         qualitySlow = 0;
         Main.stageRef.quality = StageQuality.LOW;
         qualityKnown = qualityNow();
         qualitySave("LOW",false);
         qualityLog("automatic Low after " + Math.round(fps) + " fps on " + q);
         showMapName("Quality set to Low for smoother play");
      }
      
      public static function slotX(param1:int) : Number
      {
         return [31,79,127,175,222,269,317,364][param1];
      }
      
      public static function wideNameBanner(param1:DisplayObjectContainer) : void
      {
         var sw:Number = Main.stageRef.stageWidth;
         var r:Rectangle = param1.getBounds(Main.stageRef);
         if(r.width <= 0 || r.width >= sw - 1)
         {
            return;
         }
         var k:Number = sw / r.width;
         var i:int = 0;
         while(i < param1.numChildren)
         {
            var c:DisplayObject = param1.getChildAt(i);
            if(c is TextField)
            {
               c.width *= k;
            }
            else
            {
               c.x *= k;
               c.scaleX *= k;
            }
            i++;
         }
         r = param1.getBounds(Main.stageRef);
         var p:Number = param1.parent == null ? 1 : param1.parent.transform.concatenatedMatrix.a;
         if(p != 0)
         {
            param1.x -= r.x / p;
         }
      }
      
      public static function addInterface() : void
      {
         if(MC != null && Main.MC.contains(MC))
         {
            Main.MC.removeChild(MC);
         }
         MC = new MovieClip();
         Main.MC.addChild(MC);
         BG = new interfacePlaceholder();
         MC.addChild(BG);
         BG.scaleY = hudScale;
         BG.scaleX = hudScale * Main.stageWidthOrig / 864;
         BG.x = 0;
         BG.y = Main.stageRef.stageHeight - BAR_HEIGHT * hudScale;
         configureEXPMeter();
         notificationMC = new MovieClip();
         MC.addChild(notificationMC);
         miniMapMC = new MovieClip();
         MC.addChild(miniMapMC);
         miniMapMC.scaleX = miniMapMC.scaleY = hudScale;
         miniMapMC.x = (1 - hudScale) * Main.stageRef.stageWidth;
         addEnemyInfo();
         addEnemyInfo();
         addItemInfo();
         addQuickSlots();
         addAttackIcons();
         addIntButtons();
         mapNameMC = new MovieClip();
         MC.addChild(mapNameMC);
         qualityRestore();
         statusFeedbackInstall();
      }
      
      private static function configureEXPMeter() : void
      {
         var meter:MovieClip = BG.intGameEXPMeter;
         if(expSegmentTexture == null)
         {
            expSegmentTexture = new BitmapData(58,7,true,0);
            expSegmentTexture.draw(meter.getChildAt(0));
         }
         while(meter.numChildren > 0)
         {
            meter.removeChildAt(0);
         }
         meter.scaleX = meter.scaleY = 1;
         meter.x = EXP_METER_X;
         meter.y = EXP_METER_Y;
         var i:int = 0;
         while(i < EXP_SLOT_X.length)
         {
            var segment:Bitmap = new Bitmap(expSegmentTexture,"auto",true);
            segment.x = EXP_SLOT_X[i] - EXP_METER_X;
            segment.width = EXP_SLOT_W;
            segment.height = EXP_METER_H;
            meter.addChild(segment);
            i++;
         }
         var reveal:MovieClip = BG.intCharEXPBarMask;
         while(reveal.numChildren > 0)
         {
            reveal.removeChildAt(0);
         }
         reveal.scaleX = reveal.scaleY = 1;
         reveal.x = EXP_METER_X;
         reveal.y = EXP_METER_Y;
         reveal.graphics.clear();
         reveal.graphics.beginFill(0);
         reveal.graphics.drawRect(-EXP_METER_W,0,EXP_METER_W,EXP_METER_H);
         reveal.graphics.endFill();
      }
      
      public static function disableInterface() : *
      {
      }
      
      public static function enableInterface() : *
      {
      }
      
      public static function addPauseOverlay() : *
      {
         pauseOverlay = Global.fullScreenOverlay(nightOverlay);
         MC.addChild(pauseOverlay);
         pauseOverlay.alpha = 0.5;
      }
      
      public static function removePauseOverlay() : *
      {
         MC.removeChild(pauseOverlay);
      }
      
      public static function addEnemyInfo() : *
      {
         enemyInfo = new intEnemyStats();
         MC.addChild(enemyInfo);
         enemyInfo.x = 287 + (Main.stageRef.stageWidth - 720) / 2;
         enemyInfo.y = 10;
         hideEnemyInfo();
      }
      
      public static function showEnemyInfo() : *
      {
         enemyInfo.visible = true;
         setEnemyInfo();
         updateEnemyInfo();
      }
      
      public static function setEnemyInfo() : *
      {
         enemyInfo.txtLvl.text = Enemy.curEnemy.lvl;
         enemyInfo.txtName.text = Enemy.curEnemy.charName;
      }
      
      public static function updateEnemyInfo() : *
      {
         enemyInfo.meterMask.x = -111 + 135 * Enemy.curEnemy.HP / Enemy.curEnemy.HPMax;
      }
      
      public static function hideEnemyInfo() : *
      {
         enemyInfo.visible = false;
         Enemy.curEnemy = null;
      }
      
      public static function addItemInfo() : void
      {
         itemInfoMC = new intItemNameBG();
         MC.addChild(itemInfoMC);
         itemInfoMC.x = 274 + (Main.stageRef.stageWidth - 720) / 2;
         itemInfoMC.y = 415;
         itemInfoMC.visible = false;
         itemInfoCurItem = null;
      }
      
      public static function showItemInfo(param1:Object) : void
      {
         itemInfoMC.txtName.text = param1.itemName;
         itemInfoMC.alpha = 0;
         itemInfoMC.visible = true;
         new TweenMax(itemInfoMC,0.25,{"alpha":1});
         itemInfoCurItem = param1;
      }
      
      public static function fadeItemInfo() : void
      {
         new TweenMax(itemInfoMC,0.25,{
            "alpha":0,
            "onComplete":hideItemInfo
         });
      }
      
      public static function hideItemInfo() : void
      {
         itemInfoCurItem = null;
         itemInfoMC.visible = false;
      }
      
      public static function showItemAquired(param1:Object, param2:Boolean = false) : void
      {
         itemAquiredMC = new intItemNameBG();
         MC.addChild(itemAquiredMC);
         itemAquiredMC.x = 274 + (Main.stageRef.stageWidth - 720) / 2;
         itemAquiredMC.y = 415;
         itemAquiredMC.alpha = 0;
         itemAquiredMC.visible = true;
         if(!param2)
         {
            itemAquiredMC.txtName.text = "Item Aquired: " + param1.itemName;
            new TweenMax(itemAquiredMC,0.3,{
               "alpha":1,
               "repeat":1,
               "repeatDelay":2.5,
               "yoyo":true,
               "onComplete":removeItemAquired,
               "easing":Strong.easeInOut
            });
         }
         else
         {
            itemAquiredMC.txtName.text = param1.itemName + " was used.";
            new TweenMax(itemAquiredMC,0.2,{
               "alpha":1,
               "repeat":1,
               "repeatDelay":1,
               "yoyo":true,
               "onComplete":removeItemAquired,
               "easing":Strong.easeInOut
            });
         }
      }
      
      private static function removeItemAquired() : *
      {
         Interface.MC.removeChild(itemAquiredMC);
      }
      
      public static function addHeroInfo() : void
      {
         heroStats = new intPlayerHealth();
         MC.addChild(heroStats);
         heroStats.scaleX = heroStats.scaleY = hudScale;
         heroStats.y = 2;
         heroStats.nameTxt.text = HeroInfo.charName;
         heroStats.levelTxt.text = HeroInfo.lvl;
         updateHeroHP();
         updateHeroMP();
         updateHeroEXP();
         updateHeroStamina(true);
      }
      
      public static function updateHeroHP() : void
      {
         heroStats.HPTxt.text = HeroInfo.Obj.HP + " / " + HeroInfo.Obj.HPMax;
         heroStats.intCharHPBarMask.x = 87 + Math.ceil(139 * HeroInfo.Obj.HP / HeroInfo.Obj.HPMax);
         updateHeroPic();
      }
      
      public static function updateHeroMP() : void
      {
         heroStats.MPTxt.text = HeroInfo.Obj.MP + " / " + HeroInfo.Obj.MPMax;
         heroStats.intCharMPBarMask.x = 87 + Math.ceil(139 * HeroInfo.Obj.MP / HeroInfo.Obj.MPMax);
         AttackIcon.checkIconStatus();
      }
      
      public static function updateHeroStamina(param1:Boolean = false) : void
      {
         var _loc2_:Number = NaN;
         if(HeroInfo.Obj.attackCoolTimer == null)
         {
            _loc2_ = 1;
         }
         else
         {
            _loc2_ = Number(HeroInfo.Obj.attackCoolTimer.currentProgress);
         }
         if(_loc2_ == 1 && !param1)
         {
            Sounds.playSound(Sounds.SFXStaminaCharged);
         }
         heroStats.StamTxt.text = Math.round(_loc2_ * 100) + "%";
         heroStats.intCharStamBarMask.x = 87 + Math.ceil(105 * _loc2_);
         Global.addLetterSpacing(heroStats.StamTxt,1);
      }
      
      public static function flashStamina() : *
      {
         TweenMax.from(heroStats.stamMC,0.75,{
            "colorTransform":{
               "tint":16777215,
               "tintAmount":1
            },
            "glowFilter":{
               "color":16777215,
               "alpha":1,
               "blurX":5,
               "blurY":5,
               "strength":1,
               "quality":3
            }
         });
      }
      
      public static function updateHeroPic() : void
      {
         var _loc2_:MovieClip = null;
         removeOldProfilePic();
         var _loc1_:Number = HeroInfo.Obj.HP / HeroInfo.Obj.HPMax * 100;
         if(_loc1_ <= 20)
         {
            _loc2_ = new playerPortrait5();
         }
         else if(_loc1_ <= 40)
         {
            _loc2_ = new playerPortrait4();
         }
         else if(_loc1_ <= 60)
         {
            _loc2_ = new playerPortrait3();
         }
         else if(_loc1_ <= 80)
         {
            _loc2_ = new playerPortrait2();
         }
         else
         {
            _loc2_ = new playerPortrait1();
         }
         heroStats.profilePic.addChild(_loc2_);
         _loc2_.name = "playerPortrait";
         _loc2_.addEventListener(MouseEvent.MOUSE_UP,HeroInfo.Obj.heroClick,false,0,true);
         _loc2_.addEventListener(MouseEvent.MOUSE_UP,Global.buttonClickSound,false,0,true);
      }
      
      private static function removeOldProfilePic() : void
      {
         if(heroStats.profilePic.getChildByName("playerPortrait") != null)
         {
            heroStats.profilePic.removeChild(heroStats.profilePic.getChildByName("playerPortrait"));
         }
      }
      
      public static function updateHeroEXP() : void
      {
         heroStats.levelTxt.text = HeroInfo.Obj.lvl;
         var progress:Number = HeroInfo.Obj.EXPMax > 0 ? Math.max(0,Math.min(1,HeroInfo.Obj.EXP / HeroInfo.Obj.EXPMax)) : 0;
         var _loc1_:Number = EXP_METER_X + EXP_METER_W * progress;
         new TweenMax(BG.intCharEXPBarMask,0.5,{"x":_loc1_});
         BG.EXPTxt.text = "EXP:    " + roundNumber(HeroInfo.Obj.EXP / HeroInfo.Obj.EXPMax * 100,2) + "%";
         TweenMax.to(BG.intGameEXPMeter,0,{"removeTint":true});
         new TweenMax(BG.intGameEXPMeter,0.2,{
            "colorTransform":{
               "tint":16777215,
               "tintAmount":1
            },
            "repeat":1,
            "yoyo":true
         });
      }
      
      public static function addUpgradeNotification() : *
      {
         removeUpgradeNotification();
         upgradeNotification = new btnUpgradeStats();
         MC.addChildAt(upgradeNotification,MC.getChildIndex(heroStats) + 1);
         upgradeNotification.x = 5;
         upgradeNotification.y = 72;
         upgradeNotification.addEventListener(MouseEvent.ROLL_OVER,Global.btnRollOver,false,0,true);
         upgradeNotification.addEventListener(MouseEvent.ROLL_OUT,Global.btnRollOut,false,0,true);
         upgradeNotification.addEventListener(MouseEvent.MOUSE_UP,Stats.showInterface,false,0,true);
         upgradeNotification.addEventListener(MouseEvent.MOUSE_UP,Global.buttonClickSound,false,0,true);
      }
      
      public static function removeUpgradeNotification() : *
      {
         if(upgradeNotification != null && MC.contains(upgradeNotification))
         {
            MC.removeChild(upgradeNotification);
         }
      }
      
      public static function addRangedInfo() : *
      {
         rangedInfo = new intHeroRangedBG();
         heroStats.addChild(rangedInfo);
         rangedInfo.x = 17;
         rangedInfo.y = 70;
         var _loc1_:* = new HeroInfo.Obj.weapon.itemIco();
         rangedInfo.addChild(_loc1_);
         _loc1_.stop();
         _loc1_.x = 17;
         _loc1_.y = 8;
         updateRangedAmt();
      }
      
      public static function updateRangedAmt() : uint
      {
         var _loc1_:uint = 0;
         var _loc4_:* = undefined;
         var _loc2_:* = HeroInfo.inventoryEquipment;
         var _loc3_:uint = 0;
         while(_loc3_ < _loc2_.length)
         {
            _loc4_ = _loc2_[_loc3_];
            if(_loc4_[0].itemName == HeroInfo.Obj.weapon.itemName)
            {
               _loc1_ = uint(_loc4_[1]);
               break;
            }
            _loc3_++;
         }
         rangedInfo.amtTxt.text = "x " + _loc1_;
         return _loc1_;
      }
      
      public static function removeRangedInfo() : *
      {
         heroStats.removeChild(rangedInfo);
      }
      
      public static function addPetInfo() : void
      {
         petStats = new intPetHealth();
         MC.addChildAt(petStats,MC.getChildIndex(heroStats));
         petStats.scaleX = petStats.scaleY = hudScale;
         petStats.x = 2 * hudScale;
         petStats.y = heroStats.y + heroStats.height + 2;
         petStats.nameTxt.text = PetInfo.Obj.charName;
         petStats.levelTxt.text = PetInfo.Obj.lvl;
         updatePetHP();
         updatePetEXP();
         addPetProfilePic();
         addPetControls();
         petStats.tempermentTxt.text = PetInfo.temperment;
      }
      
      public static function removePetInfo() : void
      {
         if(MC.contains(petStats))
         {
            MC.removeChild(petStats);
         }
         MiniMap.removePet();
      }
      
      public static function updatePetHP() : void
      {
         if(PetInfo.Obj != null)
         {
            petStats.HPTxt.text = PetInfo.Obj.HP + " / " + PetInfo.Obj.HPMax;
            petStats.intCharHPBarMask.x = 69 + Math.ceil(116 * PetInfo.Obj.HP / PetInfo.Obj.HPMax);
         }
      }
      
      public static function updatePetEXP() : void
      {
         petStats.EXPTxt.text = PetInfo.EXP;
         petStats.levelTxt.text = PetInfo.Obj.lvl;
         petStats.intCharEXPBarMask.x = 69 + Math.ceil(116 * PetInfo.Obj.EXP / PetInfo.Obj.EXPMax);
         petStats.EXPTxt.text = Math.floor(PetInfo.Obj.EXP / PetInfo.Obj.EXPMax * 100) + "%";
      }
      
      private static function addPetControls() : void
      {
         petAttackBtn = new btnPetAttack();
         petStats.addChild(petAttackBtn);
         petAttackBtn.x = 10;
         petAttackBtn.y = 50;
         petAttackBtn.addEventListener(MouseEvent.ROLL_OVER,Global.btnRollOver,false,0,true);
         petAttackBtn.addEventListener(MouseEvent.ROLL_OUT,petControlAttackRollOut,false,0,true);
         petAttackBtn.addEventListener(MouseEvent.MOUSE_UP,Pet.commandAttack,false,0,true);
         petAttackBtn.addEventListener(MouseEvent.MOUSE_UP,Global.buttonClickSound,false,0,true);
         petStopBtn = new btnPetStop();
         petStats.addChild(petStopBtn);
         petStopBtn.x = 36;
         petStopBtn.y = 50;
         petStopBtn.addEventListener(MouseEvent.ROLL_OVER,petControlStopRollOver,false,0,true);
         petStopBtn.addEventListener(MouseEvent.ROLL_OUT,petControlStopRollOut,false,0,true);
         petStopBtn.addEventListener(MouseEvent.MOUSE_UP,Pet.commandStopToggle,false,0,true);
         petStopBtn.addEventListener(MouseEvent.MOUSE_UP,Global.buttonClickSound,false,0,true);
         if(PetInfo.Obj.refClass.friendlySpell != null)
         {
            petAttackBtn.mouseEnabled = false;
            petAttackBtn.alpha = 0.5;
            if(PetInfo.temperment == "aggressive")
            {
               PetInfo.temperment = "assist";
            }
         }
         petTempermentNextBtn = new btnPetTemperment();
         petStats.addChild(petTempermentNextBtn);
         petTempermentNextBtn.x = 175;
         petTempermentNextBtn.y = 58;
         petTempermentNextBtn.dir = 1;
         petTempermentNextBtn.scaleX = -1;
         petTempermentNextBtn.addEventListener(MouseEvent.ROLL_OVER,Global.btnRollOver,false,0,true);
         petTempermentNextBtn.addEventListener(MouseEvent.ROLL_OUT,Global.btnRollOut,false,0,true);
         petTempermentNextBtn.addEventListener(MouseEvent.MOUSE_UP,Pet.toggleTemperment,false,0,true);
         petTempermentNextBtn.addEventListener(MouseEvent.MOUSE_UP,Global.buttonClickSound,false,0,true);
         petTempermentPrevBtn = new btnPetTemperment();
         petStats.addChild(petTempermentPrevBtn);
         petTempermentPrevBtn.x = 78;
         petTempermentPrevBtn.y = 58;
         petTempermentPrevBtn.dir = -1;
         petTempermentPrevBtn.addEventListener(MouseEvent.ROLL_OVER,Global.btnRollOver,false,0,true);
         petTempermentPrevBtn.addEventListener(MouseEvent.ROLL_OUT,Global.btnRollOut,false,0,true);
         petTempermentPrevBtn.addEventListener(MouseEvent.MOUSE_UP,Pet.toggleTemperment,false,0,true);
         petTempermentPrevBtn.addEventListener(MouseEvent.MOUSE_UP,Global.buttonClickSound,false,0,true);
         updatePetControlButtons();
      }
      
      public static function petControlAttackRollOut(param1:MouseEvent) : *
      {
         if(PetInfo.Obj.pickingTarget == false)
         {
            param1.target.gotoAndStop(1);
         }
         else
         {
            param1.target.gotoAndStop(3);
         }
      }
      
      public static function petControlStopRollOver(param1:MouseEvent) : *
      {
         if(PetInfo.Obj.commandedStop == false)
         {
            param1.target.gotoAndStop(2);
         }
         else
         {
            param1.target.gotoAndStop(5);
         }
      }
      
      public static function petControlStopRollOut(param1:MouseEvent) : *
      {
         if(PetInfo.Obj.commandedStop == false)
         {
            param1.target.gotoAndStop(1);
         }
         else
         {
            param1.target.gotoAndStop(4);
         }
      }
      
      public static function updatePetControlButtons() : *
      {
         if(PetInfo.temperment == "passive" || PetInfo.Obj.refClass.friendlySpell != null)
         {
            petAttackBtn.alpha = 0.5;
            petAttackBtn.enabled = false;
         }
         else
         {
            petAttackBtn.alpha = 1;
            petAttackBtn.enabled = true;
         }
      }
      
      private static function addPetProfilePic() : *
      {
         var _loc1_:Class = getDefinitionByName(PetInfo.Obj.refClass.spriteName) as Class;
         var _loc2_:* = new _loc1_();
         petStats.profilePic.addChild(_loc2_);
         _loc2_.gotoAndStop(3);
         _loc2_.char.stop();
         _loc2_.x = _loc2_.char.width / 2;
         _loc2_.x += 25 - _loc2_.char.width / 2;
         _loc2_.x -= _loc2_.char.x;
         _loc2_.y = _loc2_.char.height / 2;
         _loc2_.y += 20 - _loc2_.char.height / 2;
         _loc2_.y -= _loc2_.char.y;
         if(PetInfo.Obj.refClass.species == "Lizard")
         {
            _loc2_.y -= 15;
         }
         _loc2_.addEventListener(MouseEvent.MOUSE_UP,PetInfo.Obj.petClick,false,0,true);
         _loc2_.addEventListener(MouseEvent.MOUSE_UP,Global.buttonClickSound,false,0,true);
      }
      
      public static function addAttackCategories() : *
      {
         var _loc3_:Class = null;
         var _loc4_:* = undefined;
         if(attackCatBtns != null && BG.contains(attackCatBtns))
         {
            BG.removeChild(attackCatBtns);
         }
         attackCatBtns = new MovieClip();
         BG.addChild(attackCatBtns);
         var _loc1_:Array = new Array("btnCatAttacks","btnCatMagic","btnCatAbilities");
         var _loc2_:uint = 0;
         while(_loc2_ < _loc1_.length)
         {
            _loc3_ = getDefinitionByName(_loc1_[_loc2_]) as Class;
            _loc4_ = new _loc3_();
            BG.addChild(_loc4_);
            _loc4_.x = 45 + _loc2_ * 55;
            _loc4_.y = 4;
            _loc4_.cat = _loc2_;
            if(attackCat != _loc2_)
            {
               _loc4_.addEventListener(MouseEvent.ROLL_OVER,Global.btnRollOver,false,0,true);
               _loc4_.addEventListener(MouseEvent.ROLL_OUT,Global.btnRollOut,false,0,true);
               _loc4_.addEventListener(MouseEvent.MOUSE_UP,changeAttackCat,false,0,true);
               _loc4_.addEventListener(MouseEvent.MOUSE_UP,Global.buttonClickSound,false,0,true);
            }
            else
            {
               _loc4_.gotoAndStop(2);
            }
            _loc2_++;
         }
      }
      
      public static function changeAttackCat(param1:MouseEvent) : *
      {
         attackCat = param1.target.cat;
         addAttackCategories();
      }
      
      public static function updateIcons() : *
      {
         var _loc2_:* = undefined;
         var _loc1_:uint = 0;
         while(_loc1_ < HeroInfo.skillQuickSlots.length)
         {
            if(HeroInfo.skillQuickSlots[_loc1_] != null && attackIcons[_loc1_] == null)
            {
               _loc2_ = new AttackIcon(iconsMC,slotX(_loc1_),HeroInfo.skillQuickSlots[_loc1_],_loc1_ + 1);
               attackIcons[_loc1_] = _loc2_;
            }
            else if(HeroInfo.skillQuickSlots[_loc1_] == null && attackIcons[_loc1_] != null)
            {
               attackIcons[_loc1_].MC.parent.removeChild(attackIcons[_loc1_].MC);
               attackIcons[_loc1_] = null;
            }
            else if(HeroInfo.skillQuickSlots[_loc1_] != null && HeroInfo.skillQuickSlots[_loc1_].atkName != attackIcons[_loc1_].atkName)
            {
               attackIcons[_loc1_].MC.parent.removeChild(attackIcons[_loc1_].MC);
               _loc2_ = new AttackIcon(iconsMC,slotX(_loc1_),HeroInfo.skillQuickSlots[_loc1_],_loc1_ + 1);
               attackIcons[_loc1_] = _loc2_;
            }
            if(attackIcons[_loc1_] != null)
            {
               if(attackIcons[_loc1_].atkClass.cooldownTime != null && attackIcons[_loc1_].atkClass.cooldownTime.currentProgress < 1)
               {
                  attackIcons[_loc1_].continueCooldown();
               }
            }
            _loc1_++;
         }
         AttackIcon.checkIconStatus();
      }
      
      public static function addAttackIcons() : *
      {
         var _loc2_:* = undefined;
         attackIcons = new Array();
         if(iconsMC != null && BG.contains(iconsMC))
         {
            BG.removeChild(iconsMC);
         }
         iconsMC = new MovieClip();
         BG.addChild(iconsMC);
         iconsMC.y = 26;
         var _loc1_:uint = 0;
         while(_loc1_ < HeroInfo.skillQuickSlots.length)
         {
            _loc2_ = null;
            if(HeroInfo.skillQuickSlots[_loc1_] != null)
            {
               _loc2_ = new AttackIcon(iconsMC,slotX(_loc1_),HeroInfo.skillQuickSlots[_loc1_],_loc1_ + 1);
               if(_loc2_.atkClass.cooldownTime != null && _loc2_.atkClass.cooldownTime.currentProgress < 1)
               {
                  _loc2_.continueCooldown();
               }
            }
            attackIcons.push(_loc2_);
            _loc1_++;
         }
      }
      
      public static function addQuickSlots() : *
      {
         var _loc2_:* = undefined;
         var _loc3_:uint = 0;
         if(quickSlotBG != null && MC.contains(quickSlotBG))
         {
            MC.removeChild(quickSlotBG);
         }
         quickSlotBG = new intQuickSlotBG();
         MC.addChildAt(quickSlotBG,1);
         quickSlotBG.scaleX = quickSlotBG.scaleY = hudScale;
         quickSlotBG.y = 200 * hudScale;
         var _loc1_:uint = 0;
         while(_loc1_ < 5)
         {
            _loc2_ = null;
            if(HeroInfo.quickSlots[_loc1_] != null)
            {
               _loc3_ = 0;
               while(_loc3_ < HeroInfo.inventoryItems.length)
               {
                  if(HeroInfo.inventoryItems[_loc3_][0].itemName == HeroInfo.quickSlots[_loc1_][0].itemName)
                  {
                     _loc2_ = HeroInfo.inventoryItems[_loc3_];
                     break;
                  }
                  _loc3_++;
               }
            }
            if(_loc2_ != null)
            {
               new InventorySlot(quickSlotBG,9,_loc1_ * 40 + 11,_loc2_,null,true);
            }
            _loc1_++;
         }
      }
      
      private static function addIntButtons() : *
      {
         var _loc2_:uint = 0;
         var _loc3_:Class = null;
         var _loc4_:* = undefined;
         var _loc1_:* = new Array(["btnIntInventory",Inventory.showInterface,"Inventory"],["btnIntStats",Stats.showInterface,"Stats"],["btnIntQuests",ActiveQuests.showInterface,"Quests"],["btnIntSkills",Skills.showInterface,"Skills"],["btnIntPets",EggStatus.showInterface,"Egg Status"],["btnIntSettings",Settings.showInterface,"Settings"]);
         while(_loc2_ < _loc1_.length)
         {
            _loc3_ = getDefinitionByName(_loc1_[_loc2_][0]) as Class;
            _loc4_ = new _loc3_();
            BG.addChild(_loc4_);
            _loc4_.x = 450 + _loc2_ * 43;
            _loc4_.y = 46;
            _loc4_.btnName = _loc1_[_loc2_][2];
            _loc4_.addEventListener(MouseEvent.ROLL_OVER,intBtnRollOver,false,0,true);
            _loc4_.addEventListener(MouseEvent.ROLL_OUT,intBtnRollOut,false,0,true);
            _loc4_.addEventListener(MouseEvent.MOUSE_UP,_loc1_[_loc2_][1],false,0,true);
            _loc4_.addEventListener(MouseEvent.MOUSE_UP,Global.buttonClickSound,false,0,true);
            _loc2_++;
         }
      }
      
      private static function intBtnRollOver(param1:MouseEvent) : *
      {
         Global.btnRollOver(param1);
         var _loc2_:* = param1.target;
         TxtBox.addName(BG,_loc2_.x + 3,_loc2_.y - 15,_loc2_.btnName);
      }
      
      private static function intBtnRollOut(param1:MouseEvent) : *
      {
         Global.btnRollOut(param1);
         TxtBox.removeName(BG);
      }
      
      public static function addGameOver() : *
      {
         Sounds.fadeMusic(Sounds.curMusic,false,0,2);
         Sounds.playSound(Sounds.SFXGameOver);
         TweenMax.delayedCall(2,fadeScreenToTitle);
         pauseOverlay = Global.fullScreenOverlay(nightOverlay);
         MC.addChild(pauseOverlay);
         pauseOverlay.alpha = 0;
      }
      
      public static function fadeScreenToTitle() : *
      {
         new TweenMax(pauseOverlay,8,{
            "alpha":1,
            "onCompleteDelay":3,
            "onComplete":endGameOver
         });
      }
      
      private static function endGameOver() : *
      {
         Map.clearListeners();
         Map.clearTimers();
         Map.clearOldMap();
         Map.resetStats();
         Main.MC.removeChild(Interface.MC);
         Interface.MC = null;
         TitleScreen.init();
      }
      
      public static function showMapName(param1:String) : *
      {
         var _loc2_:* = new intMapName();
         mapNameMC.addChild(_loc2_);
         wideNameBanner(_loc2_);
         _loc2_.y = 380;
         _loc2_.txtMapName.text = param1;
         _loc2_.alpha = 0;
         mapNameTimer = new TweenMax(_loc2_,0.5,{
            "alpha":1,
            "repeat":1,
            "repeatDelay":3,
            "yoyo":true,
            "onComplete":removeMapName,
            "onCompleteParams":[_loc2_]
         });
      }
      
      private static function removeMapName(param1:MovieClip) : *
      {
         mapNameMC.removeChild(param1);
      }
      
      public static function showBossName(param1:String) : *
      {
         var _loc2_:* = new intBossName();
         mapNameMC.addChild(_loc2_);
         wideNameBanner(_loc2_);
         _loc2_.y = 380;
         _loc2_.txtBossName.text = param1;
         _loc2_.alpha = 0;
         mapNameTimer = new TweenMax(_loc2_,1,{
            "alpha":1,
            "repeat":1,
            "repeatDelay":2,
            "yoyo":true,
            "onComplete":removeBossName,
            "onCompleteParams":[_loc2_]
         });
      }
      
      private static function removeBossName(param1:MovieClip) : *
      {
         mapNameMC.removeChild(param1);
      }
      
      public static function roundNumber(param1:Number, param2:Number) : String
      {
         if(isNaN(param1))
         {
            return "0";
         }
         return param1.toFixed(param2);
      }
      
      private static function statusFeedbackBoostTimer(subject:Object) : Object
      {
         if(subject.MC == null)
         {
            return null;
         }
         for each(var tween in TweenMax.getTweensOf(subject.MC))
         {
            if(!tween.gc && tween.target == subject.MC && tween.vars.onComplete == subject.removeBoost)
            {
               return tween;
            }
         }
         return null;
      }
      
      public static function statusFeedbackData(subject:Object) : Array
      {
         var result:Array = [];
         if(subject == null || subject.HP <= 0)
         {
            return result;
         }
         for each(var id in ["poison","stun","freeze","slow","boost"])
         {
            var active:Boolean = false;
            var timer:Object = null;
            var label:String = "";
            var description:String = "";
            if(id == "poison")
            {
               active = Boolean(subject.poisoned);
               timer = subject.poisonTimer;
               label = "Poisoned";
               description = "Taking damage over time.";
            }
            else if(id == "stun")
            {
               active = Boolean(subject.stunned);
               timer = subject.stunTimer;
               label = "Stunned";
               description = "Temporarily unable to move or attack.";
            }
            else if(id == "freeze")
            {
               active = Boolean(subject.frozen);
               timer = subject.frozenTimer;
               label = "Frozen";
               description = "Temporarily unable to move or attack.";
            }
            else if(id == "slow")
            {
               active = Boolean(subject.slowed);
               timer = subject.slowTimer;
               label = "Slowed";
               description = "Movement speed is reduced.";
            }
            else if(id == "boost")
            {
               active = Boolean(subject.boosted);
               timer = active ? statusFeedbackBoostTimer(subject) : null;
               label = "Speed boost";
               description = "Movement speed and evasion are increased.";
            }
            if(!(!active || timer == null || timer.gc || timer.timeline == null))
            {
               if(id == "stun" || id == "freeze" || id == "slow")
               {
                  var clock:Number = Number(timer.paused ? timer.cachedPauseTime : timer.timeline.cachedTotalTime);
                  var seconds:Number = (timer.startTime - clock) * timer.cachedTimeScale;
                  var total:Number = Number(timer.delay);
               }
               else
               {
                  total = Number(timer.totalDuration);
                  seconds = total - timer.totalTime;
               }
               if(!(isNaN(seconds) || !isFinite(seconds) || seconds <= 0))
               {
                  result.push({
                     "id":id,
                     "label":label,
                     "description":description,
                     "seconds":seconds,
                     "total":total
                  });
               }
            }
         }
         return result;
      }
      
      private static function statusFeedbackText(name:String, value:String, width:Number, size:Number, bold:Boolean, color:uint) : TextField
      {
         var field:TextField = new TextField();
         field.name = name;
         field.embedFonts = true;
         field.defaultTextFormat = new TextFormat(bold ? "Helvetica Neue" : "Helvetica Neue Medium",size,color,bold);
         field.selectable = false;
         field.mouseEnabled = false;
         field.multiline = true;
         field.wordWrap = true;
         field.width = width;
         field.autoSize = "left";
         field.text = value;
         return field;
      }
      
      private static function statusFeedbackGlyph(icon:MovieClip, id:String) : void
      {
         var glyph:Shape = new Shape();
         glyph.name = "glyph";
         glyph.x = 9;
         glyph.y = 7;
         glyph.scaleX = glyph.scaleY = 0.65;
         icon.addChild(glyph);
         var g:Graphics = glyph.graphics;
         if(id == "poison")
         {
            g.beginFill(9557079);
            g.moveTo(0,-8);
            g.curveTo(-2,-4,-5,0);
            g.curveTo(-10,8,0,8);
            g.curveTo(10,8,5,0);
            g.curveTo(2,-4,0,-8);
            g.endFill();
            g.beginFill(2503964);
            g.drawCircle(-2,3,1);
            g.drawCircle(2,3,1);
            g.endFill();
         }
         else if(id == "stun")
         {
            g.beginFill(16769155);
            var i:int = 0;
            while(i < 10)
            {
               var angle:Number = -Math.PI / 2 + i * Math.PI / 5;
               var radius:Number = i % 2 == 0 ? 8 : 3.4;
               if(i == 0)
               {
                  g.moveTo(Math.cos(angle) * radius,Math.sin(angle) * radius);
               }
               else
               {
                  g.lineTo(Math.cos(angle) * radius,Math.sin(angle) * radius);
               }
               i++;
            }
            g.endFill();
         }
         else if(id == "freeze")
         {
            g.lineStyle(1.6,10937855);
            i = 0;
            while(i < 6)
            {
               angle = i * Math.PI / 3;
               var dx:Number = Math.cos(angle);
               var dy:Number = Math.sin(angle);
               g.moveTo(0,0);
               g.lineTo(dx * 8,dy * 8);
               g.moveTo(dx * 5,dy * 5);
               g.lineTo(dx * 3 - dy * 2,dy * 3 + dx * 2);
               g.moveTo(dx * 5,dy * 5);
               g.lineTo(dx * 3 + dy * 2,dy * 3 - dx * 2);
               i++;
            }
         }
         else if(id == "slow")
         {
            g.lineStyle(1.5,15842425);
            g.moveTo(-6,-7);
            g.lineTo(6,-7);
            g.moveTo(-6,7);
            g.lineTo(6,7);
            g.moveTo(-5,-6);
            g.lineTo(5,6);
            g.moveTo(5,-6);
            g.lineTo(-5,6);
            g.beginFill(15842425);
            g.moveTo(0,2);
            g.lineTo(-4,6);
            g.lineTo(4,6);
            g.endFill();
         }
         else
         {
            g.lineStyle(2.5,16769155);
            g.moveTo(-6,6);
            g.lineTo(0,0);
            g.lineTo(6,6);
            g.moveTo(-6,-1);
            g.lineTo(0,-7);
            g.lineTo(6,-1);
         }
      }
      
      public static function statusFeedbackInstall() : void
      {
         var previous:MovieClip = MC.getChildByName("statusFeedback") as MovieClip;
         if(previous != null)
         {
            MC.removeChild(previous);
         }
         var layer:MovieClip = new MovieClip();
         layer.name = "statusFeedback";
         layer.mouseEnabled = false;
         layer.lastTick = -1000;
         layer.hovered = null;
         MC.addChild(layer);
         for each(var role in ["hero","pet","enemy"])
         {
            var strip:MovieClip = new MovieClip();
            strip.name = role;
            strip.mouseEnabled = false;
            strip.subject = null;
            layer.addChild(strip);
            for each(var id in ["poison","stun","freeze","slow","boost"])
            {
               var icon:MovieClip = new MovieClip();
               icon.name = "status_" + id;
               icon.mouseChildren = false;
               icon.visible = false;
               icon.data = null;
               icon.graphics.lineStyle(1,11115387);
               icon.graphics.beginFill(4209202,0.96);
               icon.graphics.drawRoundRect(0,0,18,24,5,5);
               icon.graphics.endFill();
               statusFeedbackGlyph(icon,id);
               var counter:TextField = statusFeedbackText("timer","",18,8,true,16777215);
               counter.autoSize = "none";
               counter.multiline = false;
               counter.wordWrap = false;
               counter.height = 13;
               var format:TextFormat = counter.defaultTextFormat;
               format.align = "center";
               counter.defaultTextFormat = format;
               counter.x = 0;
               counter.y = 11;
               icon.addChild(counter);
               strip.addChild(icon);
               icon.addEventListener(MouseEvent.ROLL_OVER,statusFeedbackOver,false,0,true);
               icon.addEventListener(MouseEvent.ROLL_OUT,statusFeedbackOut,false,0,true);
            }
         }
         var tip:MovieClip = new MovieClip();
         tip.name = "statusTooltip";
         tip.mouseEnabled = false;
         tip.mouseChildren = false;
         tip.visible = false;
         tip.addChild(statusFeedbackText("title","",192,11,true,16777215));
         tip.addChild(statusFeedbackText("description","",192,10,false,4208943));
         tip.addChild(statusFeedbackText("remaining","",192,10,true,4208943));
         layer.addChild(tip);
         layer.addEventListener(Event.ENTER_FRAME,statusFeedbackTick,false,0,true);
         layer.addEventListener(Event.REMOVED_FROM_STAGE,statusFeedbackRemoved,false,0,true);
         statusFeedbackTick(new Event(Event.ENTER_FRAME));
      }
      
      private static function statusFeedbackRemoved(event:Event) : void
      {
         if(event.target != event.currentTarget)
         {
            return;
         }
         var layer:MovieClip = event.currentTarget as MovieClip;
         layer.removeEventListener(Event.ENTER_FRAME,statusFeedbackTick);
         layer.removeEventListener(Event.REMOVED_FROM_STAGE,statusFeedbackRemoved);
         layer.hovered = null;
         var tip:DisplayObject = layer.getChildByName("statusTooltip");
         if(tip != null)
         {
            tip.visible = false;
         }
      }
      
      private static function statusFeedbackAnchor(panel:MovieClip) : Boolean
      {
         return panel != null && panel.parent == MC && panel.visible;
      }
      
      private static function statusFeedbackRender(layer:MovieClip, role:String, subject:Object, panel:MovieClip) : void
      {
         var strip:MovieClip = layer.getChildByName(role) as MovieClip;
         if(subject != strip.subject && layer.hovered != null && layer.hovered.parent == strip)
         {
            statusFeedbackDismiss(layer);
         }
         strip.subject = subject;
         var data:Array = statusFeedbackAnchor(panel) ? statusFeedbackData(subject) : [];
         strip.visible = data.length > 0;
         var i:int = 0;
         while(i < strip.numChildren)
         {
            var icon:MovieClip = strip.getChildAt(i) as MovieClip;
            icon.visible = false;
            icon.data = null;
            i++;
         }
         if(!strip.visible)
         {
            return;
         }
         if(MC.getChildIndex(layer) < MC.getChildIndex(panel))
         {
            MC.setChildIndex(layer,MC.getChildIndex(panel));
         }
         var backing:DisplayObject = panel.getChildByName("BG");
         var bounds:Rectangle = (backing != null ? backing : panel).getBounds(layer);
         var columns:int = role == "enemy" ? 5 : 2;
         strip.layoutWidth = Math.min(columns,data.length) * 22 - 4;
         strip.layoutHeight = Math.ceil(data.length / columns) * 27 - 3;
         strip.x = Math.max(4,Math.min(bounds.right + 4,Main.stageRef.stageWidth - strip.layoutWidth - 4));
         strip.y = Math.max(4,Math.min(role == "enemy" ? bounds.bottom - 24 : bounds.top + 3,Main.stageRef.stageHeight - strip.layoutHeight - 4));
         if(role == "pet")
         {
            var hero:MovieClip = layer.getChildByName("hero") as MovieClip;
            if(hero.visible && strip.x < hero.x + hero.layoutWidth + 2 && strip.x + strip.layoutWidth + 2 > hero.x)
            {
               strip.y = Math.max(strip.y,hero.y + hero.layoutHeight + 3);
            }
         }
         i = 0;
         while(i < data.length)
         {
            icon = strip.getChildByName("status_" + data[i].id) as MovieClip;
            icon.data = data[i];
            icon.x = i % columns * 22;
            icon.y = int(i / columns) * 27;
            icon.visible = true;
            var text:TextField = icon.getChildByName("timer") as TextField;
            var seconds:Number = Number(data[i].seconds);
            var value:String = seconds >= 3600 ? String(Math.ceil(seconds / 3600)) + "h" : (seconds >= 100 ? String(Math.ceil(seconds / 60)) + "m" : String(Math.ceil(seconds)) + "s");
            if(text.text != value)
            {
               text.text = value;
            }
            i++;
         }
      }
      
      private static function statusFeedbackDismiss(layer:MovieClip) : void
      {
         layer.hovered = null;
         layer.getChildByName("statusTooltip").visible = false;
      }
      
      private static function statusFeedbackOver(event:MouseEvent) : void
      {
         var icon:MovieClip = event.currentTarget as MovieClip;
         var layer:MovieClip = icon.parent.parent as MovieClip;
         if(Game.isPaused || icon.data == null)
         {
            return;
         }
         layer.hovered = icon;
         statusFeedbackTooltip(layer);
      }
      
      private static function statusFeedbackOut(event:MouseEvent) : void
      {
         var icon:MovieClip = event.currentTarget as MovieClip;
         var layer:MovieClip = icon.parent.parent as MovieClip;
         if(layer.hovered == icon)
         {
            statusFeedbackDismiss(layer);
         }
      }
      
      private static function statusFeedbackTooltip(layer:MovieClip) : void
      {
         var icon:MovieClip = layer.hovered as MovieClip;
         if(icon == null || !icon.visible || !icon.parent.visible || icon.data == null || Game.isPaused)
         {
            statusFeedbackDismiss(layer);
            return;
         }
         var data:Object = icon.data;
         var tip:MovieClip = layer.getChildByName("statusTooltip") as MovieClip;
         var title:TextField = tip.getChildByName("title") as TextField;
         var description:TextField = tip.getChildByName("description") as TextField;
         var remaining:TextField = tip.getChildByName("remaining") as TextField;
         title.text = data.label;
         description.text = data.description;
         remaining.text = "Remaining: " + Math.ceil(data.seconds) + "s";
         title.x = description.x = remaining.x = 9;
         title.y = 5;
         description.y = 32;
         remaining.y = description.y + description.height + 5;
         var height:Number = remaining.y + remaining.height + 8;
         tip.graphics.clear();
         tip.graphics.lineStyle(1,11115387);
         tip.graphics.beginFill(15985620);
         tip.graphics.drawRoundRect(0,0,210,height,8,8);
         tip.graphics.endFill();
         tip.graphics.lineStyle(0,0,0);
         tip.graphics.beginFill(4867389);
         tip.graphics.drawRoundRect(1,1,208,26,7,7);
         tip.graphics.endFill();
         var bounds:Rectangle = icon.getBounds(layer);
         tip.x = Math.max(4,Math.min(bounds.left,Main.stageRef.stageWidth - 214));
         tip.y = bounds.bottom + 6;
         if(tip.y + height > Main.stageRef.stageHeight - 4)
         {
            tip.y = Math.max(4,bounds.top - height - 6);
         }
         tip.visible = true;
      }
      
      private static function statusFeedbackTick(event:Event) : void
      {
         var layer:MovieClip = event.currentTarget as MovieClip;
         if(layer == null && MC != null)
         {
            layer = MC.getChildByName("statusFeedback") as MovieClip;
         }
         if(layer == null || layer.parent != MC)
         {
            return;
         }
         var now:int = getTimer();
         if(now - Number(layer.lastTick) < 90)
         {
            return;
         }
         layer.lastTick = now;
         statusFeedbackRender(layer,"hero",HeroInfo.Obj,heroStats);
         statusFeedbackRender(layer,"pet",PetInfo.Obj,petStats);
         statusFeedbackRender(layer,"enemy",Enemy.curEnemy,enemyInfo);
         if(layer.hovered != null)
         {
            statusFeedbackTooltip(layer);
         }
      }
      
      public static function statusFeedbackFingerprint() : String
      {
         return "0ed1cbb7e6b4ce7badffe2c14c51cd9f0ef8cd3306eaca45d534b74b232da484";
      }
      
      private static function qualityNow() : String
      {
         return Main.stageRef.quality.toUpperCase();
      }
      
      private static function qualityLog(param1:String) : void
      {
         if(ExternalInterface.available)
         {
            try
            {
               ExternalInterface.call("castawayPerfLog","[quality] " + param1);
            }
            catch(e:Error)
            {
            }
         }
      }
      
      private static function qualitySave(param1:String, param2:Boolean) : void
      {
         if(qualitySO == null)
         {
            return;
         }
         try
         {
            qualitySO.data.q = param1;
            qualitySO.data.manual = param2;
            qualitySO.flush();
         }
         catch(e:Error)
         {
         }
      }
      
      private static function qualityStored() : String
      {
         var q:String = qualitySO == null ? null : qualitySO.data.q as String;
         return q == "LOW" || q == "MEDIUM" || q == "HIGH" ? q : null;
      }
      
      private static function qualityRestore() : void
      {
         var q:String;
         if(qualityWatching)
         {
            return;
         }
         qualityWatching = true;
         try
         {
            qualitySO = SharedObject.getLocal("castawayQuality");
         }
         catch(e:Error)
         {
            qualitySO = null;
         }
         q = qualityStored();
         if(q != null)
         {
            Main.stageRef.quality = q.toLowerCase();
            qualityLog("restored " + q + (qualitySO.data.manual == true ? " (chosen in Settings)" : " (automatic)"));
         }
         qualityKnown = qualityNow();
         qualityStart = getTimer();
         Main.stageRef.addEventListener(Event.ENTER_FRAME,qualityFrame);
      }
      
      private static function qualityFrame(param1:Event) : void
      {
         var now:int = getTimer();
         var q:String = qualityNow();
         if(Game.isPaused || MC == null || MC.stage == null)
         {
            if(Game.isPaused && q != qualityKnown)
            {
               qualityKnown = q;
               qualitySave(q,true);
               qualitySlow = 0;
               qualityLog("chosen in Settings: " + q);
            }
            qualityFrames = 0;
            qualityStart = now;
            return;
         }
         if(q != qualityKnown)
         {
            var stored:String = qualityStored();
            if(stored != null && stored != q)
            {
               Main.stageRef.quality = stored.toLowerCase();
               q = qualityNow();
            }
            qualityKnown = q;
         }
         var _loc7_:int = int(qualityFrames + 1);
         qualityFrames = _loc7_;
         if(now - qualityStart < 3000)
         {
            return;
         }
         var fps:Number = qualityFrames * 1000 / (now - qualityStart);
         qualityFrames = 0;
         qualityStart = now;
         if(q == "LOW" || qualitySO == null || qualitySO.data.manual == true)
         {
            qualitySlow = 0;
            return;
         }
         qualitySlow = fps < 25 ? qualitySlow + 1 : 0;
         if(qualitySlow < 3)
         {
            return;
         }
         qualitySlow = 0;
         Main.stageRef.quality = StageQuality.LOW;
         qualityKnown = qualityNow();
         qualitySave("LOW",false);
         qualityLog("automatic Low after " + Math.round(fps) + " fps on " + q);
         showMapName("Quality set to Low for smoother play");
      }
      
      private static function wideNameBanner(param1:DisplayObjectContainer) : void
      {
         var sw:Number = Main.stageRef.stageWidth;
         var r:Rectangle = param1.getBounds(Main.stageRef);
         if(r.width <= 0 || r.width >= sw - 1)
         {
            return;
         }
         var k:Number = sw / r.width;
         var i:int = 0;
         while(i < param1.numChildren)
         {
            var c:DisplayObject = param1.getChildAt(i);
            if(c is TextField)
            {
               c.width *= k;
            }
            else
            {
               c.x *= k;
               c.scaleX *= k;
            }
            i++;
         }
         r = param1.getBounds(Main.stageRef);
         var p:Number = param1.parent == null ? 1 : param1.parent.transform.concatenatedMatrix.a;
         if(p != 0)
         {
            param1.x -= r.x / p;
         }
      }
   }
}

