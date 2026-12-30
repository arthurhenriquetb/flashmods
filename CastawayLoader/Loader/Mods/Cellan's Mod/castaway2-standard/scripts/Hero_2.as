package
{
   import Accessories.*;
   import Attacks.Default;
   import Attacks.Spin;
   import Effects.GateOpen;
   import Interfaces.*;
   import MapEvents.GameIntro;
   import Projectiles.Boomerang;
   import Spells.*;
   import Weapons.Hands.Fists;
   import com.greensock.TweenMax;
   import flash.display.MovieClip;
   import flash.events.Event;
   import flash.events.KeyboardEvent;
   import flash.events.MouseEvent;
   import flash.events.TimerEvent;
   import flash.utils.Timer;
   import flash.utils.getDefinitionByName;
   import flash.utils.getTimer;
   import flash.utils.setTimeout;
   
   public class Hero extends Character
   {
      
      public static var mouseListener:Object;
      
      public static var oldMoves:Array;
      
      public static var regenTimer:TweenMax;
      
      public static var regenTimerMP:TweenMax;
      
      public static var blinkTimer:TweenMax;
      
      public static var breathTimer:TweenMax;
      
      public static var mousePressed:Boolean = false;
      
      public static var disableShooting:Boolean = false;
      
      public static var stuckCount:uint = 0;
      
      private static var perfCalls:uint = 0;
      
      private static var perfTotalMs:Number = 0;
      
      private static var perfStateMs:Number = 0;
      
      private static var perfInventoryMs:Number = 0;
      
      private static var perfMovementMs:Number = 0;
      
      private static var perfMiniMapMs:Number = 0;
      
      private static var perfPropMs:Number = 0;
      
      public var lastDamage:Number;
      
      private var regenDelay:uint = 10;
      
      private var regenDelayMP:uint = 15;
      
      public var keyIsUp:Boolean = true;
      
      public var key_up:Boolean = false;
      
      public var key_right:Boolean = false;
      
      public var key_down:Boolean = false;
      
      public var key_left:Boolean = false;
      
      public var key_space:Boolean = false;
      
      public var arrowkey_down:Boolean = false;
      
      public var movingDiag:Boolean = false;
      
      public var walking:Boolean = false;
      
      public var timer:Timer;
      
      public var onLinkTile:Boolean = false;
      
      public var attacking:Boolean = false;
      
      public var curAttackObject:Class;
      
      public var enemiesHit:Array;
      
      public var equipMC_Weapon:MovieClip;
      
      public var equipMC_Shield:MovieClip;
      
      public var equipMC_Armor_Helmet:MovieClip;
      
      public var equipMC_Armor_Torso_Chest:MovieClip;
      
      public var equipMC_Armor_Arms_ShoulderLeft:MovieClip;
      
      public var equipMC_Armor_Arms_ShoulderRight:MovieClip;
      
      public var equipMC_Armor_Arms_ArmLeft:MovieClip;
      
      public var equipMC_Armor_Arms_ArmRight:MovieClip;
      
      public var equipMC_Armor_Legs_LegLeft:MovieClip;
      
      public var equipMC_Armor_Legs_LegRight:MovieClip;
      
      public var equipMC_Armor_Legs_ThighRight:MovieClip;
      
      public var equipMC_Armor_Legs_ThighLeft:MovieClip;
      
      public var lastAttack:String;
      
      public var heroStam:uint = 100;
      
      public var onIce:Boolean = false;
      
      public var iceDelay:int = -1;
      
      public var slipCount:int = -1;
      
      public var iceSliding:Boolean = false;
      
      public function Hero(param1:Number, param2:Number, param3:String)
      {
         super();
         addCharacter(param1,param2,param3);
         getStartingDirection();
         HeroInfo.Obj = this;
         oldMoves = new Array();
         this.enemiesHit = new Array();
         this.setInfo();
         this.keys();
         Interface.addHeroInfo();
         MiniMap.addHero();
         Hero.regenTimer = TweenMax.delayedCall(this.regenDelay,this.checkDamageRegen);
         Hero.regenTimerMP = TweenMax.delayedCall(this.regenDelayMP,this.checkMPRegen);
         this.beginBlinkTimer();
         this.beginBreathTimer();
         AttackIcon.checkIconStatus();
         charMC.addEventListener(MouseEvent.MOUSE_UP,this.heroClick,false,0,true);
         charMC.addEventListener(MouseEvent.MOUSE_UP,Global.buttonClickSound,false,0,true);
         if(Map.baseTileArr[ytile][xtile].linkTile)
         {
            this.onLinkTile = true;
         }
         this.checkForEffects();
         this.addEquipment();
         Inventory.checkBurden();
         if(HeroInfo.Obj.weapon != null && Boolean(HeroInfo.Obj.weapon.ranged))
         {
            Interface.addRangedInfo();
         }
         if(HeroInfo.upgradePoints > 0)
         {
            Interface.addUpgradeNotification();
         }
         var _loc4_:int = Math.ceil(HP / HPMax * 100);
         if(_loc4_ < 15)
         {
            flashDamage(Interface.heroStats,true);
         }
      }
      
      public static function detectKeys() : *
      {
         var _loc2_:* = undefined;
         var _loc3_:uint = 0;
         var _loc4_:uint = 0;
         var _loc5_:uint = 0;
         var _loc6_:uint = 0;
         var _perfStart_:int = getTimer();
         var _perfStep_:int = _perfStart_;
         var _perfOverweight_:Boolean = false;
         var _loc1_:* = HeroInfo.Obj;
         if(_loc1_.recoiling || _loc1_.attacking)
         {
            var _loc11_:Number = stuckCount + 1;
            stuckCount = _loc11_;
            if(stuckCount > 90)
            {
               stuckCount = 0;
               _loc1_.attacking = false;
               Attack.endRecoil(_loc1_);
            }
         }
         else
         {
            stuckCount = 0;
         }
         if(!_loc1_.onIce && !_loc1_.iceSliding && _loc1_.slipCount > 0)
         {
            _loc1_.slipCount = 0;
            if(!_loc1_.slowed && !_loc1_.boosted && !_loc1_.recoiling)
            {
               _loc1_.charSpeed = _loc1_.charSpeedOrig;
            }
         }
         perfStateMs += getTimer() - _perfStep_;
         _perfStep_ = getTimer();
         if(!_loc1_.recoiling && !_loc1_.attacking && !_loc1_.stunned && !_loc1_.frozen && !GameIntro.introWalk || _loc1_.iceSliding && !_loc1_.recoiling && !_loc1_.stunned && !_loc1_.frozen)
         {
            _perfOverweight_ = Inventory.getTotalWeight() > Inventory.getMaxWeight();
            perfInventoryMs += getTimer() - _perfStep_;
            _perfStep_ = getTimer();
            if(_perfOverweight_)
            {
               _loc1_.charMC.char.gotoAndStop(1);
               _loc1_.walking = false;
               HeroInfo.Obj.equip();
               perfMovementMs += getTimer() - _perfStep_;
            }
            else
            {
               _loc2_ = false;
               if(checkForSliding(_loc1_))
               {
                  ++_loc1_.iceDelay;
                  _loc1_.iceSliding = true;
                  _loc1_.slipCount = 0;
                  _loc2_ = Movement.moveChar(_loc1_,_loc1_.dirx,_loc1_.diry);
                  if(!_loc1_.attacking)
                  {
                     _loc1_.charMC.char.gotoAndPlay("idle");
                     _loc1_.equip();
                     _loc1_.walking = false;
                  }
               }
               else
               {
                  if(!Equipment.isItemEquipped(IceShoes) && Boolean(_loc1_.onIce) || HeroInfo.accessory.length > 0 && Equipment.isItemEquipped(IceShoes) && Boolean(_loc1_.onIce))
                  {
                     if(_loc1_.onIce && !_loc1_.iceSliding && _loc1_.slipCount < 10 && _loc1_.slipCount != -1)
                     {
                        ++_loc1_.slipCount;
                        _loc1_.charSpeed = 2;
                     }
                     else
                     {
                        _loc1_.charSpeed = _loc1_.charSpeedOrig;
                     }
                  }
                  if(Boolean(_loc1_.key_down) && Boolean(_loc1_.key_right))
                  {
                     _loc2_ = Movement.moveChar(_loc1_,0.75,0.75);
                  }
                  else if(Boolean(_loc1_.key_up) && Boolean(_loc1_.key_right))
                  {
                     _loc2_ = Movement.moveChar(_loc1_,0.75,-0.75);
                  }
                  else if(Boolean(_loc1_.key_up) && Boolean(_loc1_.key_left))
                  {
                     _loc2_ = Movement.moveChar(_loc1_,-0.75,-0.75);
                  }
                  else if(Boolean(_loc1_.key_down) && Boolean(_loc1_.key_left))
                  {
                     _loc2_ = Movement.moveChar(_loc1_,-0.75,0.75);
                  }
                  else if(_loc1_.key_right)
                  {
                     _loc2_ = Movement.moveChar(_loc1_,1,0);
                  }
                  else if(_loc1_.key_left)
                  {
                     _loc2_ = Movement.moveChar(_loc1_,-1,0);
                  }
                  else if(_loc1_.key_up)
                  {
                     _loc2_ = Movement.moveChar(_loc1_,0,-1);
                  }
                  else if(_loc1_.key_down)
                  {
                     _loc2_ = Movement.moveChar(_loc1_,0,1);
                  }
                  if(_loc2_)
                  {
                     _loc1_.iceDelay = 0;
                     _loc1_.iceSliding = false;
                  }
                  if(Boolean(_loc2_) && _loc1_.walking == false)
                  {
                     _loc1_.charMC.char.gotoAndPlay("walk");
                     _loc1_.equip();
                     _loc1_.walking = true;
                  }
               }
               perfMovementMs += getTimer() - _perfStep_;
               _perfStep_ = getTimer();
               MiniMap.updateHeroPosition();
               perfMiniMapMs += getTimer() - _perfStep_;
               _perfStep_ = getTimer();
               _loc3_ = uint(Math.max(0,Math.floor(-Map.mapMC.y / Map.tileHeight) - 4));
               _loc5_ = uint(Math.min(Map.curMapArr[1].length,Math.ceil((Map.centery * 2 - Map.mapMC.y) / Map.tileHeight) + 5));
               while(_loc3_ < _loc5_)
               {
                  _loc4_ = uint(Math.max(0,Math.floor(-Map.mapMC.x / Map.tileWidth) - 4));
                  _loc6_ = uint(Math.min(Map.curMapArr[1][_loc3_].length,Math.ceil((Map.centerx * 2 - Map.mapMC.x) / Map.tileWidth) + 5));
                  while(_loc4_ < _loc6_)
                  {
                     if(Map.curMapArr[1][_loc3_][_loc4_] != 0 && Map.curMapArr[1][_loc3_][_loc4_] != undefined)
                     {
                        if(Map.baseTileArr[_loc3_][_loc4_].propGFX != null && !Map.baseTileArr[_loc3_][_loc4_].breakable && !Map.baseTileArr[_loc3_][_loc4_].material && !Map.baseTileArr[_loc3_][_loc4_].isSigil && !Map.baseTileArr[_loc3_][_loc4_].isGate)
                        {
                           if(_loc1_.charMC.charHit.hitTestObject(Map.baseTileArr[_loc3_][_loc4_].propGFX) && _loc1_.MC.y < Map.baseTileArr[_loc3_][_loc4_].propMC.y && !Map.baseTileArr[_loc3_][_loc4_].walkable || PetInfo.Obj != null && PetInfo.Obj.HP > 0 && PetInfo.Obj.charMC.charHit.hitTestObject(Map.baseTileArr[_loc3_][_loc4_].propGFX) && PetInfo.Obj.MC.y < Map.baseTileArr[_loc3_][_loc4_].propMC.y && !Map.baseTileArr[_loc3_][_loc4_].walkable)
                           {
                              Map.baseTileArr[_loc3_][_loc4_].propGFX.alpha = 0.5;
                           }
                           else
                           {
                              Map.baseTileArr[_loc3_][_loc4_].propGFX.alpha = 1;
                           }
                        }
                     }
                     _loc4_++;
                  }
                  _loc3_++;
               }
               perfPropMs += getTimer() - _perfStep_;
            }
         }
         perfTotalMs += getTimer() - _perfStart_;
         _loc11_ = perfCalls + 1;
         perfCalls = _loc11_;
      }
      
      public static function performanceReport(param1:uint) : String
      {
         var _loc2_:String = null;
         if(param1 == 0)
         {
            param1 = 1;
         }
         _loc2_ = "heroDetail calls=" + Math.round(perfCalls * 10 / param1) / 10 + " phases=total:" + performanceAverage(perfTotalMs,param1) + ",state:" + performanceAverage(perfStateMs,param1) + ",inventory:" + performanceAverage(perfInventoryMs,param1) + ",movement:" + performanceAverage(perfMovementMs,param1) + ",minimap:" + performanceAverage(perfMiniMapMs,param1) + ",prop:" + performanceAverage(perfPropMs,param1) + ",outside:" + performanceAverage(Math.max(0,perfTotalMs - perfStateMs - perfInventoryMs - perfMovementMs - perfMiniMapMs - perfPropMs),param1);
         resetPerformanceCounters();
         return _loc2_;
      }
      
      private static function performanceAverage(param1:Number, param2:uint) : Number
      {
         return Math.round(param1 * 10 / param2) / 10;
      }
      
      private static function resetPerformanceCounters() : void
      {
         perfCalls = 0;
         perfTotalMs = 0;
         perfStateMs = 0;
         perfInventoryMs = 0;
         perfMovementMs = 0;
         perfMiniMapMs = 0;
         perfPropMs = 0;
      }
      
      private static function checkForSliding(param1:Object) : Boolean
      {
         var _loc2_:uint = 15;
         var _loc3_:Boolean = false;
         if(HeroInfo.accessory.length > 0 && Equipment.isItemEquipped(IceShoes))
         {
            _loc3_ = false;
         }
         else if(param1.onIce && param1.iceDelay != -1 && param1.iceDelay < _loc2_ && !param1.key_up && !param1.key_right && !param1.key_down && !param1.key_left || Boolean(param1.iceSliding) && param1.iceDelay < _loc2_)
         {
            _loc3_ = true;
         }
         return _loc3_;
      }
      
      public static function attackHotKey(param1:uint) : *
      {
         if(HeroInfo.Obj.HP > 0 && Game.isPaused == false && Interface.attackIcons[param1 - 1] != null)
         {
            Interface.attackIcons[param1 - 1].initAttack();
         }
      }
      
      public function heroClick(param1:MouseEvent = null) : *
      {
         addIndicator();
      }
      
      private function checkForEffects() : *
      {
         var _loc1_:uint = 0;
         var _loc2_:Number = NaN;
         var _loc3_:* = undefined;
         var _loc4_:* = undefined;
         var _loc5_:* = undefined;
         if(FireSprite.spriteArr != null && FireSprite.spriteArr.length > 0)
         {
            _loc1_ = 0;
            while(_loc1_ < FireSprite.spriteArr.length)
            {
               setTimeout(FireSprite.spriteArr[_loc1_].addGraphic,_loc1_ * 200,this);
               _loc1_++;
            }
         }
         if(Boost.boostTimer != null && Boost.boostTimer.currentProgress < 1)
         {
            _loc2_ = Boost.boostTimer.currentTime;
            Boost.boostTimer.kill();
            setBoostTimer(_loc2_);
         }
         if(HeroInfo.poisonTimer != null)
         {
            _loc3_ = HeroInfo.poisonTimer.totalDuration;
            _loc4_ = HeroInfo.poisonTimer.currentProgress;
            _loc5_ = _loc3_ - _loc3_ * _loc4_;
            this.poison(_loc5_,null,true);
         }
      }
      
      private function setInfo() : *
      {
         charType = "hero";
         charName = HeroInfo.charName;
         lvl = HeroInfo.lvl;
         STR = HeroInfo.STR;
         weapSTR = HeroInfo.weapSTR;
         DEF = HeroInfo.DEF;
         AGI = HeroInfo.AGI;
         MAG = HeroInfo.MAG;
         HP = HeroInfo.HP;
         HPMax = getMaxHP();
         MP = HeroInfo.MP;
         MPMax = getMaxMP();
         EXP = HeroInfo.EXP;
         EXPMax = getEXPNeeded();
         charSpeed = 7;
         charSpeedOrig = charSpeed;
      }
      
      private function checkDamageRegen() : *
      {
         var _loc1_:Number = NaN;
         if(getTimer() - this.lastDamage > 10000 || !this.lastDamage)
         {
            if(HP < HPMax && !Game.isPaused && HP > 0)
            {
               _loc1_ = Math.round(HeroInfo.AGI / 2 + 1 * 0.01);
               HP += _loc1_;
               if(HP > HPMax)
               {
                  HP = HPMax;
               }
               Interface.updateHeroHP();
            }
         }
         Hero.regenTimer = TweenMax.delayedCall(this.regenDelay,this.checkDamageRegen);
      }
      
      private function checkMPRegen() : *
      {
         var _loc1_:Number = NaN;
         if(getTimer() - this.lastDamage > 10000 || !this.lastDamage)
         {
            if(MP < MPMax && !Game.isPaused)
            {
               _loc1_ = Math.round(HeroInfo.AGI / 4 + 1 * 0.01);
               MP += _loc1_;
               if(MP > MPMax)
               {
                  MP = MPMax;
               }
               Interface.updateHeroMP();
            }
         }
         Hero.regenTimerMP = TweenMax.delayedCall(this.regenDelayMP,this.checkMPRegen);
      }
      
      public function keys() : void
      {
         Key.initialize(Main.stageRef);
         this.timer = new Timer(50);
         this.timer.addEventListener(TimerEvent.TIMER,this.checkKeyUp);
         Main.stageRef.addEventListener(KeyboardEvent.KEY_DOWN,this.keyActions);
         Main.stageRef.addEventListener(KeyboardEvent.KEY_UP,this.keyActionsUp);
         Main.stageRef.addEventListener(Event.DEACTIVATE,this.stopWalk);
      }
      
      public function stopWalk(param1:Event) : void
      {
         if(HeroInfo.Obj != null && HeroInfo.Obj.HP > 0)
         {
            HeroInfo.Obj.key_up = false;
            HeroInfo.Obj.key_right = false;
            HeroInfo.Obj.key_down = false;
            HeroInfo.Obj.key_left = false;
            this.beginBlinkTimer();
            this.beginBreathTimer();
            HeroInfo.Obj.charMC.char.gotoAndStop("idle");
            HeroInfo.Obj.walking = false;
            HeroInfo.Obj.equip();
         }
      }
      
      public function keyActions(param1:KeyboardEvent) : void
      {
         switch(param1.keyCode)
         {
            case 32:
               if(!Game.isPaused && HeroInfo.Obj.HP > 0 && !HeroInfo.Obj.recoiling && HeroInfo.Obj.attacking != true && !HeroInfo.Obj.stunned && !HeroInfo.Obj.frozen)
               {
                  if(this.checkInteractive())
                  {
                     HeroInfo.Obj.charMC.char.gotoAndStop("idle");
                     HeroInfo.Obj.walking = false;
                     HeroInfo.Obj.equip();
                  }
                  else if(Map.baseTileArr[HeroInfo.Obj.ytile][HeroInfo.Obj.xtile].loot != null)
                  {
                     this.takeLoot(Map.baseTileArr[HeroInfo.Obj.ytile][HeroInfo.Obj.xtile]);
                  }
                  else if(this.key_space == false)
                  {
                     if(HeroInfo.IntroMap2Equip || !HeroInfo.IntroMap2Equip && HeroInfo.weapon != null && HeroInfo.weapon != Fists)
                     {
                        if(HeroInfo.weapon.projectile != Boomerang || HeroInfo.weapon.projectile == Boomerang && !HeroInfo.Obj.attackCoolDown)
                        {
                           Attack.init(HeroInfo.Obj,Default);
                        }
                     }
                  }
                  this.key_space = true;
               }
               else if(Game.isPaused && Dialogue.dialogueOpen && this.key_space == false)
               {
                  this.key_space = true;
                  Dialogue.checkForSegment();
               }
               break;
            case 87:
            case 38:
               this.timer.start();
               this.key_up = true;
               break;
            case 68:
            case 39:
               this.timer.start();
               this.key_right = true;
               break;
            case 83:
            case 40:
               this.timer.start();
               this.key_down = true;
               break;
            case 65:
            case 37:
               this.timer.start();
               this.key_left = true;
               break;
            case 49:
               Hero.attackHotKey(1);
               break;
            case 50:
               Hero.attackHotKey(2);
               break;
            case 51:
               Hero.attackHotKey(3);
               break;
            case 52:
               Hero.attackHotKey(4);
               break;
            case 53:
               Hero.attackHotKey(5);
               break;
            case 54:
               Hero.attackHotKey(6);
               break;
            case 55:
               Hero.attackHotKey(7);
               break;
            case 56:
               Hero.attackHotKey(8);
         }
         if(param1.keyCode == 87 || param1.keyCode == 68 || param1.keyCode == 83 || param1.keyCode == 65 || param1.keyCode == 38 || param1.keyCode == 39 || param1.keyCode == 40 || param1.keyCode == 37)
         {
            if(!this.arrowkey_down)
            {
               this.arrowkey_down = true;
            }
            else if(this.arrowkey_down)
            {
               this.movingDiag = true;
            }
            blinkTimer.kill();
            breathTimer.kill();
         }
      }
      
      public function keyActionsUp(param1:KeyboardEvent) : void
      {
         switch(param1.keyCode)
         {
            case 32:
               this.key_space = false;
               break;
            case 87:
            case 38:
               this.key_up = false;
               break;
            case 68:
            case 39:
               this.key_right = false;
               break;
            case 83:
            case 40:
               this.key_down = false;
               break;
            case 65:
            case 37:
               this.key_left = false;
         }
         if(param1.keyCode == 87 || param1.keyCode == 68 || param1.keyCode == 83 || param1.keyCode == 65 || param1.keyCode == 38 || param1.keyCode == 39 || param1.keyCode == 40 || param1.keyCode == 37)
         {
            if(!this.key_up && !this.key_right && !this.key_down && !this.key_left && param1.keyCode != 32 && HeroInfo.Obj.attacking == false && !Game.isPaused && !GameIntro.introWalk)
            {
               this.beginBlinkTimer();
               this.beginBreathTimer();
               HeroInfo.Obj.charMC.char.gotoAndStop("idle");
               HeroInfo.Obj.walking = false;
            }
         }
         if(param1.keyCode == 87 || param1.keyCode == 68 || param1.keyCode == 83 || param1.keyCode == 65 || param1.keyCode == 38 || param1.keyCode == 39 || param1.keyCode == 40 || param1.keyCode == 37)
         {
            if(this.movingDiag)
            {
               this.movingDiag = false;
            }
            else if(!this.movingDiag && this.arrowkey_down)
            {
               this.arrowkey_down = false;
            }
         }
      }
      
      public function checkKeyUp(param1:TimerEvent) : void
      {
         var _loc2_:Boolean = this.checkMoveKeysPressed();
         if(_loc2_ && this.key_up || _loc2_ && this.key_right || _loc2_ && this.key_down || _loc2_ && this.key_left)
         {
            this.timer.stop();
            this.key_up = false;
            this.key_right = false;
            this.key_down = false;
            this.key_left = false;
            this.arrowkey_down = false;
            this.movingDiag = false;
            this.beginBlinkTimer();
            this.beginBreathTimer();
            HeroInfo.Obj.charMC.char.gotoAndStop("idle");
            HeroInfo.Obj.walking = false;
         }
         else if(_loc2_)
         {
            this.timer.stop();
         }
      }
      
      private function checkMoveKeysPressed() : Boolean
      {
         var _loc1_:Boolean = false;
         if(!Key.isDown(32) && !Key.isDown(87) && !Key.isDown(38) && !Key.isDown(68) && !Key.isDown(39) && !Key.isDown(83) && !Key.isDown(40) && !Key.isDown(65) && !Key.isDown(37))
         {
            _loc1_ = true;
         }
         return _loc1_;
      }
      
      public function checkInteractive() : Boolean
      {
         var _loc1_:Object = null;
         if(charDirection == 3)
         {
            if(Map.baseTileArr[ytile + 1] != null && Map.baseTileArr[0][xtile] != null)
            {
               _loc1_ = Map.baseTileArr[ytile + 1][xtile];
            }
         }
         else if(charDirection == 1)
         {
            if(Map.baseTileArr[ytile - 1] != null && Map.baseTileArr[0][xtile] != null)
            {
               _loc1_ = Map.baseTileArr[ytile - 1][xtile];
            }
         }
         else if(charDirection == 2)
         {
            if(Map.baseTileArr[ytile] != null && Map.baseTileArr[0][xtile + 1] != null)
            {
               _loc1_ = Map.baseTileArr[ytile][xtile + 1];
            }
         }
         else if(charDirection == 4)
         {
            if(Map.baseTileArr[ytile] != null && Map.baseTileArr[0][xtile - 1] != null)
            {
               _loc1_ = Map.baseTileArr[ytile][xtile - 1];
            }
         }
         if(_loc1_ != null)
         {
            if(_loc1_.isStore)
            {
               if(_loc1_.storeParams != null)
               {
                  _loc1_.storeFunc.apply(null,_loc1_.storeParams);
               }
               else
               {
                  _loc1_.storeFunc();
               }
               return true;
            }
            if(_loc1_.isForge)
            {
               Inventory.showInterface(null,_loc1_);
               return true;
            }
            if(_loc1_.isSign)
            {
               Dialogue.showDialogue([["",_loc1_.signTxt]]);
               return true;
            }
            if(_loc1_.isSigil)
            {
               _loc1_.sigilRef.initSigil(_loc1_);
               return true;
            }
            if(_loc1_.isStatue)
            {
               Interface.showItemAquired(_loc1_.statueRef.itemObj);
               _loc1_.removeStatue();
               return true;
            }
            if(_loc1_.isGate)
            {
               if(_loc1_.gateRef.keyItem != null)
               {
                  if(Inventory.checkInventoryForItem(_loc1_.gateRef.keyItem) == true)
                  {
                     Interface.showItemAquired(_loc1_.gateRef.keyItem,true);
                     setTimeout(GateOpen.beginEffect,300,_loc1_.gateRef);
                  }
                  else
                  {
                     TxtBox.addWarning(Interface.MC,410,_loc1_.gateRef.keyItem.itemName + " required.");
                     setTimeout(TxtBox.removeWarning,1000,Interface.MC);
                  }
               }
               return true;
            }
            return false;
         }
         return false;
      }
      
      public function addEquipment() : *
      {
         var _loc3_:uint = 0;
         var _loc1_:Array = new Array(HeroInfo.weapon,HeroInfo.armorArms,HeroInfo.armorHelmet,HeroInfo.armorLegs,HeroInfo.armorTorso,HeroInfo.shield,HeroInfo.accessory);
         var _loc2_:uint = 0;
         while(_loc2_ < _loc1_.length)
         {
            if(_loc1_[_loc2_] != HeroInfo.accessory)
            {
               if(_loc1_[_loc2_] != null)
               {
                  Equipment.equipItem(_loc1_[_loc2_]);
               }
            }
            else if(HeroInfo.accessory.length > 0)
            {
               _loc3_ = 0;
               while(_loc3_ < HeroInfo.accessory.length)
               {
                  Equipment.equipItem(HeroInfo.accessory[_loc3_],true);
                  _loc3_++;
               }
            }
            _loc2_++;
         }
         this.equip();
      }
      
      public function equip() : *
      {
         this.equipWeapon();
         this.equipShield();
         this.equipHelmet();
         this.equipTorso();
         this.equipArms();
         this.equipLegs();
      }
      
      private function cellanAppearance(slot:String):*
      {
         if(HeroInfo.cellanCosmetics && HeroInfo.cellanCosmetics[slot]) return HeroInfo.cellanCosmetics[slot];
         return HeroInfo[slot];
      }
      public function equipWeapon() : *
      {
         var _loc1_:* = undefined;
         if(charMC.char.weaponMC.numChildren > 0)
         {
            charMC.char.weaponMC.removeChild(this.equipMC_Weapon);
         }
         var appearance:* = this.cellanAppearance("weapon");
         if(HeroInfo.cellanCosmetics && HeroInfo.cellanCosmetics.weapon) charMC.char.weaponMC.visible = true;
         if(appearance != null)
         {
            if((HeroInfo.cellanCosmetics && HeroInfo.cellanCosmetics.weapon) || !(HeroInfo.Obj.attackCoolDown == true && this.cellanAppearance("weapon").projectile != null && Boolean(this.cellanAppearance("weapon").projectile.projReturns)))
            {
               _loc1_ = new appearance.MC();
               this.equipMC_Weapon = charMC.char.weaponMC.addChild(_loc1_);
               if(this.cellanAppearance("weapon").projectile == null)
               {
               }
            }
         }
      }
      
      public function equipShield() : *
      {
         var _loc1_:Class = null;
         var _loc2_:* = undefined;
         if(charMC.char.ARMR_Shield.numChildren > 0)
         {
            charMC.char.ARMR_Shield.removeChild(this.equipMC_Shield);
         }
         if(this.cellanAppearance("shield") != null)
         {
            if(HeroInfo.Obj.charDirection != 3)
            {
               _loc1_ = getDefinitionByName(this.cellanAppearance("shield").MC + "_back") as Class;
            }
            else
            {
               _loc1_ = getDefinitionByName(this.cellanAppearance("shield").MC + "_front") as Class;
            }
            _loc2_ = new _loc1_();
            this.equipMC_Shield = charMC.char.ARMR_Shield.addChild(_loc2_);
         }
      }
      
      public function equipHelmet() : *
      {
         var _loc1_:Class = null;
         var _loc2_:* = undefined;
         if(charMC.char.ARMR_Helmet.numChildren > 0)
         {
            charMC.char.ARMR_Helmet.removeChild(this.equipMC_Armor_Helmet);
         }
         if(this.cellanAppearance("armorHelmet") != null)
         {
            _loc1_ = getDefinitionByName(this.cellanAppearance("armorHelmet").MC + "_" + this.getArmorDirection()) as Class;
            _loc2_ = new _loc1_();
            this.equipMC_Armor_Helmet = charMC.char.ARMR_Helmet.addChild(_loc2_);
         }
      }
      
      public function equipTorso() : *
      {
         var _loc3_:Class = null;
         var _loc4_:* = undefined;
         var _loc1_:Array = new Array(["ARMR_Chest","equipMC_Armor_Torso_Chest","armorTorso","Chest"]);
         var _loc2_:uint = 0;
         while(_loc2_ < _loc1_.length)
         {
            if(charMC.char[_loc1_[_loc2_][0]].numChildren > 0)
            {
               charMC.char[_loc1_[_loc2_][0]].removeChild(this[_loc1_[_loc2_][1]]);
            }
            if(this.cellanAppearance(_loc1_[_loc2_][2]) != null)
            {
               _loc3_ = getDefinitionByName(this.cellanAppearance(_loc1_[_loc2_][2]).MC + _loc1_[_loc2_][3] + "_" + this.getArmorDirection()) as Class;
               _loc4_ = new _loc3_();
               this[_loc1_[_loc2_][1]] = charMC.char[_loc1_[_loc2_][0]].addChild(_loc4_);
            }
            _loc2_++;
         }
      }
      
      public function equipArms() : *
      {
         var _loc3_:Class = null;
         var _loc4_:* = undefined;
         var _loc1_:Array = new Array(["ARMR_ShoulderLeft","equipMC_Armor_Arms_ShoulderLeft","armorArms","Shoulder"],["ARMR_ShoulderRight","equipMC_Armor_Arms_ShoulderRight","armorArms","Shoulder"],["ARMR_ArmLeft","equipMC_Armor_Arms_ArmLeft","armorArms","Arm"],["ARMR_ArmRight","equipMC_Armor_Arms_ArmRight","armorArms","Arm"]);
         var _loc2_:uint = 0;
         while(_loc2_ < _loc1_.length)
         {
            if(charMC.char[_loc1_[_loc2_][0]] != null)
            {
               if(charMC.char[_loc1_[_loc2_][0]].numChildren > 0)
               {
                  charMC.char[_loc1_[_loc2_][0]].removeChild(this[_loc1_[_loc2_][1]]);
               }
               if(this.cellanAppearance(_loc1_[_loc2_][2]) != null)
               {
                  _loc3_ = getDefinitionByName(this.cellanAppearance(_loc1_[_loc2_][2]).MC + _loc1_[_loc2_][3] + "_" + this.getArmorDirection()) as Class;
                  _loc4_ = new _loc3_();
                  this[_loc1_[_loc2_][1]] = charMC.char[_loc1_[_loc2_][0]].addChild(_loc4_);
               }
            }
            _loc2_++;
         }
      }
      
      public function equipLegs() : *
      {
         var _loc3_:Class = null;
         var _loc4_:* = undefined;
         var _loc1_:Array = new Array(["ARMR_LegLeft","equipMC_Armor_Legs_LegLeft","armorLegs","Leg","left"],["ARMR_LegRight","equipMC_Armor_Legs_LegRight","armorLegs","Leg","right"],["ARMR_ThighLeft","equipMC_Armor_Legs_ThighLeft","armorLegs","Thigh"],["ARMR_ThighRight","equipMC_Armor_Legs_ThighRight","armorLegs","Thigh"]);
         var _loc2_:uint = 0;
         while(_loc2_ < _loc1_.length)
         {
            if(charMC.char[_loc1_[_loc2_][0]] != null)
            {
               if(charMC.char[_loc1_[_loc2_][0]].numChildren > 0)
               {
                  charMC.char[_loc1_[_loc2_][0]].removeChild(this[_loc1_[_loc2_][1]]);
               }
               if(this.cellanAppearance(_loc1_[_loc2_][2]) != null)
               {
                  if(this.getArmorDirection() == "E")
                  {
                     if(_loc1_[_loc2_][4] == "left")
                     {
                        if(charDirection == 2)
                        {
                           _loc3_ = getDefinitionByName(this.cellanAppearance(_loc1_[_loc2_][2]).MC + _loc1_[_loc2_][3] + "_" + this.getArmorDirection() + "_Back") as Class;
                        }
                        else
                        {
                           _loc3_ = getDefinitionByName(this.cellanAppearance(_loc1_[_loc2_][2]).MC + _loc1_[_loc2_][3] + "_" + this.getArmorDirection() + "_Front") as Class;
                        }
                     }
                     else if(_loc1_[_loc2_][4] == "right")
                     {
                        if(charDirection == 2)
                        {
                           _loc3_ = getDefinitionByName(this.cellanAppearance(_loc1_[_loc2_][2]).MC + _loc1_[_loc2_][3] + "_" + this.getArmorDirection() + "_Front") as Class;
                        }
                        else
                        {
                           _loc3_ = getDefinitionByName(this.cellanAppearance(_loc1_[_loc2_][2]).MC + _loc1_[_loc2_][3] + "_" + this.getArmorDirection() + "_Back") as Class;
                        }
                     }
                  }
                  else
                  {
                     _loc3_ = getDefinitionByName(this.cellanAppearance(_loc1_[_loc2_][2]).MC + _loc1_[_loc2_][3] + "_" + this.getArmorDirection()) as Class;
                  }
                  _loc4_ = new _loc3_();
                  this[_loc1_[_loc2_][1]] = charMC.char[_loc1_[_loc2_][0]].addChild(_loc4_);
               }
            }
            _loc2_++;
         }
      }
      
      public function getArmorDirection() : String
      {
         var _loc1_:String = "";
         switch(charDirection)
         {
            case 1:
               _loc1_ = "N";
               break;
            case 2:
               _loc1_ = "E";
               break;
            case 3:
               _loc1_ = "S";
               break;
            case 4:
               _loc1_ = "E";
               break;
            default:
               _loc1_ = "E";
         }
         return _loc1_;
      }
      
      public function beginBlinkTimer() : *
      {
         this.endBlinkTimer();
         blinkTimer = TweenMax.delayedCall(Math.random() * 3 + 0.5,this.blinkEyes);
      }
      
      public function endBlinkTimer() : *
      {
         if(blinkTimer != null)
         {
            blinkTimer.kill();
         }
      }
      
      public function blinkEyes() : *
      {
         if(!Game.isPaused && HeroInfo.Obj.charDirection != 1 && HeroInfo.Obj != null && HeroInfo.Obj.attacking == false && HeroInfo.Obj.attackCoolDown == false && HeroInfo.Obj.HP > 0)
         {
            HeroInfo.Obj.charMC.char.eyesMC.gotoAndPlay(2);
         }
         this.beginBlinkTimer();
      }
      
      public function beginBreathTimer() : *
      {
         this.endBreathTimer();
         breathTimer = TweenMax.delayedCall(Math.random() * 2 + 2,this.breathAnim);
      }
      
      public function endBreathTimer() : *
      {
         if(breathTimer != null)
         {
            breathTimer.kill();
         }
      }
      
      public function breathAnim() : *
      {
         if(!Game.isPaused && HeroInfo.Obj.attacking == false && HeroInfo.Obj.attackCoolDown == false)
         {
            HeroInfo.Obj.charMC.char.gotoAndPlay("idle");
         }
         this.beginBreathTimer();
      }
      
      public function takeLoot(param1:Tile) : *
      {
         if(Inventory.isInventoryFull(param1.loot) == false)
         {
            Sounds.playSound(Sounds.SFXItemPickUp);
            if(!HeroInfo.IntroMap2Stick)
            {
               HeroInfo.IntroMap2Stick = true;
               TutorialInventory.showInterface();
            }
            if(!HeroInfo.tutEgg && param1.loot.itemName == "Monster Egg")
            {
               HeroInfo.tutEgg = true;
               TutorialEggs.showInterface();
            }
            if(!HeroInfo.IntroMap5FirstOre && param1.loot.itemName == "Iron Ore")
            {
               HeroInfo.IntroMap5FirstOre = true;
            }
            if(!HeroInfo.hasBloodOfCrius && param1.loot.itemName == "Blood of Crius")
            {
               HeroInfo.hasBloodOfCrius = true;
            }
            else if(!HeroInfo.hasBloodOfOceanus && param1.loot.itemName == "Blood of Oceanus")
            {
               HeroInfo.hasBloodOfOceanus = true;
            }
            else if(!HeroInfo.hasBloodOfCronus && param1.loot.itemName == "Blood of Cronus")
            {
               HeroInfo.hasBloodOfCronus = true;
            }
            else if(!HeroInfo.hasBloodOfIapetus && param1.loot.itemName == "Blood of Iapetus")
            {
               HeroInfo.hasBloodOfIapetus = true;
            }
            else if(!HeroInfo.hasBloodOfGaea && param1.loot.itemName == "Blood of Gaea")
            {
               HeroInfo.hasBloodOfGaea = true;
            }
            else if(!HeroInfo.hasBloodOfCoeus && param1.loot.itemName == "Blood of Coeus")
            {
               HeroInfo.hasBloodOfCoeus = true;
            }
            else if(!HeroInfo.hasBloodOfHyperion && param1.loot.itemName == "Blood of Hyperion")
            {
               HeroInfo.hasBloodOfHyperion = true;
            }
            Inventory.addItemToInventory(param1.loot,param1);
            Quest.checkItemQuest(param1.loot);
            param1.removeLoot();
            Interface.hideItemInfo();
         }
         else
         {
            TxtBox.addWarning(Interface.MC,410,"Your inventory is full.");
            setTimeout(TxtBox.removeWarning,1000,Interface.MC);
         }
      }
      
      public function initRangedAttack() : *
      {
         TweenMax.delayedCall(0.2,this.shootRangedWeapon);
      }
      
      public function shootRangedWeapon() : *
      {
         if(weapon.projectile.projReturns == true)
         {
            charMC.char.weaponMC.visible = false;
         }
         new Projectile(this,weapon);
         this.checkRangedRemaining();
      }
      
      public function checkRangedRemaining() : *
      {
         if(weapon.projectile.projReturns != true)
         {
            Inventory.removeItemFromInventory(weapon,false);
         }
         var _loc1_:uint = Interface.updateRangedAmt();
         if(_loc1_ == 0)
         {
            Equipment.unequipItem(weapon);
            Equipment.equipItem(Fists);
            Interface.removeRangedInfo();
         }
      }
      
      public function addAttackAnimation() : *
      {
         var _loc1_:* = undefined;
         switch(charDirection)
         {
            case 1:
               if(HeroInfo.Obj.curAttackObject != Spin)
               {
                  _loc1_ = new tmpAttackFront();
               }
               else
               {
                  _loc1_ = _loc1_ = new tmpAttackSpinFront();
               }
               charMC.attackMC.addChild(_loc1_);
               _loc1_.scaleY = -1;
               break;
            case 2:
               if(HeroInfo.Obj.curAttackObject != Spin)
               {
                  _loc1_ = new tmpAttackSide();
               }
               else
               {
                  _loc1_ = _loc1_ = new tmpAttackSpinSide();
               }
               charMC.attackMC.addChild(_loc1_);
               break;
            case 3:
               if(HeroInfo.Obj.curAttackObject != Spin)
               {
                  _loc1_ = new tmpAttackFront();
               }
               else
               {
                  _loc1_ = _loc1_ = new tmpAttackSpinFront();
               }
               charMC.attackMC.addChild(_loc1_);
               _loc1_.scaleX = -1;
               break;
            case 4:
               if(HeroInfo.Obj.curAttackObject != Spin)
               {
                  _loc1_ = new tmpAttackSide();
               }
               else
               {
                  _loc1_ = _loc1_ = new tmpAttackSpinSide();
               }
               charMC.attackMC.addChild(_loc1_);
               _loc1_.scaleX = -1;
         }
         charMC.attackMC.alpha = 0;
         if(weapon.ranged)
         {
            this.initRangedAttack();
         }
      }
      
      public function enemyAlreadyHit(param1:Object) : Boolean
      {
         var _loc2_:Boolean = false;
         var _loc3_:uint = 0;
         while(_loc3_ < this.enemiesHit.length)
         {
            if(this.enemiesHit[_loc3_][0] == param1 && this.enemiesHit[_loc3_][1] == HeroInfo.Obj.curAttackObject.atkName)
            {
               _loc2_ = true;
            }
            _loc3_++;
         }
         return _loc2_;
      }
      
      public function die() : *
      {
         Main.stageRef.removeEventListener(KeyboardEvent.KEY_DOWN,HeroInfo.Obj.keyActions);
         Main.stageRef.removeEventListener(KeyboardEvent.KEY_UP,HeroInfo.Obj.keyActionsUp);
         Time.globalTimer.kill();
         Sounds.playSound(Sounds.SFXHumanDeath);
         HeroInfo.Obj.charDirection = 2;
         charMC.gotoAndStop(5);
         HeroInfo.Obj.walking = false;
         HeroInfo.Obj.equip();
         Hero.blinkTimer.kill();
         Hero.breathTimer.kill();
         charMC.char.eyesMC.gotoAndStop(4);
         if(Map.charTileArr[ytile][xtile] == this)
         {
            Map.charTileArr[ytile][xtile] = new Object();
            Map.charTileArr[ytile][xtile].charType = null;
         }
         this.removeHeroFromAttackingArrs();
         setTimeout(Interface.addGameOver,1000);
      }
      
      private function removeHeroFromAttackingArrs() : *
      {
         var _loc1_:uint = 0;
         while(_loc1_ < Map.enemyArr.length)
         {
            Attack.removeAttackingEnemy(Map.enemyArr[_loc1_],this);
            _loc1_++;
         }
      }
      
      public function storeInfo() : *
      {
         HeroInfo.lvl = lvl;
         HeroInfo.HP = HP;
         HeroInfo.MP = MP;
         HeroInfo.EXP = EXP;
      }
   }
}

