package
{
   import Enemies.*;
   import Interfaces.*;
   import Spells.*;
   import com.crypto.Hash;
   import com.greensock.TweenMax;
   import flash.display.MovieClip;
   import flash.net.SharedObject;
   import flash.utils.getQualifiedClassName;
   
   public class Game
   {
      
      public static var materialTimer:TweenMax;
      
      public static var autoSaveEnabled:Boolean = true;
      
      public static var isPaused:Boolean = false;
      
      public static var materialRespawnTime:uint = 60;
      
      public static var allowMaterialSpawn:Boolean = true;
      
      private static var lastBackupTime:Number = 0;
      
      private static const BACKUP_MIN_INTERVAL:Number = 120000;
      
      public function Game()
      {
         super();
      }
      
      public static function checkForSavedGame() : *
      {
      }
      
      public static function autoSave() : *
      {
         var _loc1_:* = new intAutoSaveTxt();
         Interface.MC.addChild(_loc1_);
         _loc1_.x = Math.round((Main.stageRef.stageWidth - 720) / 2);
         _loc1_.y = 12;
         _loc1_.alpha = 0;
         _loc1_.saveTxt.text = "Auto Saving...";
         new TweenMax(_loc1_,0.5,{
            "alpha":1,
            "yoyo":true,
            "repeat":1,
            "repeatDelay":0.5,
            "onComplete":removeAutoSave,
            "onCompleteParams":[_loc1_]
         });
         saveProgress(null,true);
      }
      
      public static function removeAutoSave(param1:MovieClip) : *
      {
         if(Interface.MC.contains(param1))
         {
            Interface.MC.removeChild(param1);
         }
      }
      
      private static function rotateAutoBackups() : *
      {
         var _loc1_:SharedObject = SharedObject.getLocal("c2SaveAuto");
         if(_loc1_.data.heroInfo == null)
         {
            return;
         }
         var _loc2_:Number = new Date().time;
         if(lastBackupTime != 0 && _loc2_ - lastBackupTime < BACKUP_MIN_INTERVAL)
         {
            return;
         }
         lastBackupTime = _loc2_;
         copySaveObject("c2SaveAutoBak2","c2SaveAutoBak3");
         copySaveObject("c2SaveAutoBak1","c2SaveAutoBak2");
         copySaveObject("c2SaveAuto","c2SaveAutoBak1");
      }
      
      private static function copySaveObject(param1:String, param2:String) : *
      {
         var _loc4_:SharedObject;
         var _loc5_:String = null;
         var _loc3_:SharedObject = SharedObject.getLocal(param1);
         if(_loc3_.data.heroInfo == null)
         {
            return;
         }
         _loc4_ = SharedObject.getLocal(param2);
         for(_loc5_ in _loc3_.data)
         {
            _loc4_.data[_loc5_] = _loc3_.data[_loc5_];
         }
         try
         {
            _loc4_.flush();
         }
         catch(e:Error)
         {
         }
      }
      
      public static function saveProgress(param1:uint, param2:Boolean = false) : *
      {
         var _loc3_:SharedObject = null;
         var _loc4_:String = null;
         var _loc5_:uint = 0;
         var _loc6_:Object = null;
         var _loc7_:* = undefined;
         if(!param2)
         {
            _loc3_ = SharedObject.getLocal("c2Save" + param1);
            _loc4_ = "c2Save" + param1;
         }
         else
         {
            _loc3_ = SharedObject.getLocal("c2SaveAuto");
            _loc4_ = "c2SaveAuto";
            rotateAutoBackups();
         }
         _loc3_.data.saveDate = getFullDate();
         _loc3_.data.heroInfo = new Object();
         if(!HeroInfo.cellanCosmetics)
         {
            HeroInfo.cellanCosmetics = {};
         }
         _loc3_.data.heroInfo.cellanCosmetics = {
            "weapon":getQualifiedClassName(HeroInfo.cellanCosmetics["weapon"]),
            "shield":getQualifiedClassName(HeroInfo.cellanCosmetics["shield"]),
            "armorHelmet":getQualifiedClassName(HeroInfo.cellanCosmetics["armorHelmet"]),
            "armorTorso":getQualifiedClassName(HeroInfo.cellanCosmetics["armorTorso"]),
            "armorArms":getQualifiedClassName(HeroInfo.cellanCosmetics["armorArms"]),
            "armorLegs":getQualifiedClassName(HeroInfo.cellanCosmetics["armorLegs"]),
            "hidden_weapon":getQualifiedClassName(HeroInfo.cellanCosmetics["hidden_weapon"]),
            "hidden_shield":getQualifiedClassName(HeroInfo.cellanCosmetics["hidden_shield"]),
            "hidden_armorHelmet":getQualifiedClassName(HeroInfo.cellanCosmetics["hidden_armorHelmet"]),
            "hidden_armorTorso":getQualifiedClassName(HeroInfo.cellanCosmetics["hidden_armorTorso"]),
            "hidden_armorArms":getQualifiedClassName(HeroInfo.cellanCosmetics["hidden_armorArms"]),
            "hidden_armorLegs":getQualifiedClassName(HeroInfo.cellanCosmetics["hidden_armorLegs"])
         };
         _loc3_.data.heroInfo.charName = [HeroInfo.charName,encryptValue(HeroInfo.charName)];
         _loc3_.data.heroInfo.gold = [HeroInfo.gold,encryptValue(String(HeroInfo.gold))];
         _loc3_.data.heroInfo.lvl = [HeroInfo.Obj.lvl,encryptValue(String(HeroInfo.Obj.lvl))];
         _loc3_.data.heroInfo.ngPlusLevel = [HeroInfo.ngPlusLevel,encryptValue(String(HeroInfo.ngPlusLevel))];
         _loc3_.data.heroInfo.gameCompleted = [HeroInfo.gameCompleted,encryptValue(String(HeroInfo.gameCompleted))];
         _loc3_.data.heroInfo.HP = [HeroInfo.Obj.HP,encryptValue(String(HeroInfo.Obj.HP))];
         _loc3_.data.heroInfo.EXP = [HeroInfo.Obj.EXP,encryptValue(String(HeroInfo.Obj.EXP))];
         _loc3_.data.heroInfo.MP = [HeroInfo.Obj.MP,encryptValue(String(HeroInfo.Obj.MP))];
         _loc3_.data.heroInfo.STR = [HeroInfo.STR,encryptValue(String(HeroInfo.STR))];
         _loc3_.data.heroInfo.DEF = [HeroInfo.DEF,encryptValue(String(HeroInfo.DEF))];
         _loc3_.data.heroInfo.AGI = [HeroInfo.AGI,encryptValue(String(HeroInfo.AGI))];
         _loc3_.data.heroInfo.MAG = [HeroInfo.MAG,encryptValue(String(HeroInfo.MAG))];
         _loc3_.data.heroInfo.upgradePoints = [HeroInfo.upgradePoints,encryptValue(String(HeroInfo.upgradePoints))];
         _loc3_.data.heroInfo.skillPoints = [HeroInfo.skillPoints,encryptValue(String(HeroInfo.skillPoints))];
         _loc3_.data.heroInfo.inventoryEquipment = clone2DArray(HeroInfo.inventoryEquipment);
         convertClasses2D(_loc3_.data.heroInfo.inventoryEquipment);
         _loc3_.data.heroInfo.inventoryEquipment = [_loc3_.data.heroInfo.inventoryEquipment,encryptValue(String(_loc3_.data.heroInfo.inventoryEquipment))];
         _loc3_.data.heroInfo.inventoryItems = clone2DArray(HeroInfo.inventoryItems);
         convertClasses2D(_loc3_.data.heroInfo.inventoryItems);
         _loc3_.data.heroInfo.inventoryItems = [_loc3_.data.heroInfo.inventoryItems,encryptValue(String(_loc3_.data.heroInfo.inventoryItems))];
         _loc3_.data.heroInfo.inventoryMaterials = clone2DArray(HeroInfo.inventoryMaterials);
         convertClasses2D(_loc3_.data.heroInfo.inventoryMaterials);
         _loc3_.data.heroInfo.inventoryMaterials = [_loc3_.data.heroInfo.inventoryMaterials,encryptValue(String(_loc3_.data.heroInfo.inventoryMaterials))];
         _loc3_.data.heroInfo.inventoryPremium = clone2DArray(HeroInfo.inventoryPremium);
         convertClasses2D(_loc3_.data.heroInfo.inventoryPremium);
         _loc3_.data.heroInfo.inventoryPremium = [_loc3_.data.heroInfo.inventoryPremium,encryptValue(String(_loc3_.data.heroInfo.inventoryPremium))];
         _loc3_.data.heroInfo.petBloodNum = [HeroInfo.petBloodNum,encryptValue(String(HeroInfo.petBloodNum))];
         _loc3_.data.heroInfo.quickSlots = cloneNDArray(HeroInfo.quickSlots);
         convertClassesND(_loc3_.data.heroInfo.quickSlots);
         _loc3_.data.heroInfo.quickSlots = [_loc3_.data.heroInfo.quickSlots,encryptValue(String(_loc3_.data.heroInfo.quickSlots))];
         _loc3_.data.heroInfo.weapon = [getQualifiedClassName(HeroInfo.weapon),encryptValue(getQualifiedClassName(HeroInfo.weapon))];
         _loc3_.data.heroInfo.armorHelmet = [getQualifiedClassName(HeroInfo.armorHelmet),encryptValue(getQualifiedClassName(HeroInfo.armorHelmet))];
         _loc3_.data.heroInfo.armorTorso = [getQualifiedClassName(HeroInfo.armorTorso),encryptValue(getQualifiedClassName(HeroInfo.armorTorso))];
         _loc3_.data.heroInfo.armorArms = [getQualifiedClassName(HeroInfo.armorArms),encryptValue(getQualifiedClassName(HeroInfo.armorArms))];
         _loc3_.data.heroInfo.armorLegs = [getQualifiedClassName(HeroInfo.armorLegs),encryptValue(getQualifiedClassName(HeroInfo.armorLegs))];
         _loc3_.data.heroInfo.shield = [getQualifiedClassName(HeroInfo.shield),encryptValue(getQualifiedClassName(HeroInfo.shield))];
         _loc3_.data.heroInfo.accessory = cloneNDArray(HeroInfo.accessory);
         convertClassesND(_loc3_.data.heroInfo.accessory);
         _loc3_.data.heroInfo.accessory = [_loc3_.data.heroInfo.accessory,encryptValue(String(_loc3_.data.heroInfo.accessory))];
         _loc3_.data.heroInfo.atksAttacks = cloneNDArray(HeroInfo.atksAttacks);
         convertClassesND(_loc3_.data.heroInfo.atksAttacks);
         _loc3_.data.heroInfo.atksAttacks = [_loc3_.data.heroInfo.atksAttacks,encryptValue(String(_loc3_.data.heroInfo.atksAttacks))];
         _loc3_.data.heroInfo.atksMagic = cloneNDArray(HeroInfo.atksMagic);
         convertClassesND(_loc3_.data.heroInfo.atksMagic);
         _loc3_.data.heroInfo.atksMagic = [_loc3_.data.heroInfo.atksMagic,encryptValue(String(_loc3_.data.heroInfo.atksMagic))];
         _loc3_.data.heroInfo.skillQuickSlots = cloneNDArray(HeroInfo.skillQuickSlots);
         convertClassesND(_loc3_.data.heroInfo.skillQuickSlots);
         _loc3_.data.heroInfo.skillQuickSlots = [_loc3_.data.heroInfo.skillQuickSlots,encryptValue(String(_loc3_.data.heroInfo.skillQuickSlots))];
         _loc3_.data.heroInfo.curQuests = clone2DArray(HeroInfo.curQuests);
         convertClasses2D(_loc3_.data.heroInfo.curQuests);
         _loc3_.data.heroInfo.curQuests = [_loc3_.data.heroInfo.curQuests,encryptValue(String(_loc3_.data.heroInfo.curQuests))];
         _loc3_.data.heroInfo.completedQuests = cloneNDArray(HeroInfo.completedQuests);
         convertClassesND(_loc3_.data.heroInfo.completedQuests);
         _loc3_.data.heroInfo.completedQuests = [_loc3_.data.heroInfo.completedQuests,encryptValue(String(_loc3_.data.heroInfo.completedQuests))];
         _loc3_.data.heroInfo.teleportAreas = cloneNDArray(HeroInfo.teleportAreas);
         convertClassesND(_loc3_.data.heroInfo.teleportAreas);
         _loc3_.data.heroInfo.teleportAreas = [_loc3_.data.heroInfo.teleportAreas,encryptValue(String(_loc3_.data.heroInfo.teleportAreas))];
         _loc3_.data.heroInfo.itemsCrafted = cloneNDArray(HeroInfo.itemsCrafted);
         convertClassesND(_loc3_.data.heroInfo.itemsCrafted);
         _loc3_.data.heroInfo.itemsCrafted = [_loc3_.data.heroInfo.itemsCrafted,encryptValue(String(_loc3_.data.heroInfo.itemsCrafted))];
         _loc3_.data.heroInfo.statuesUnlocked = cloneNDArray(HeroInfo.statuesUnlocked);
         convertClassesND(_loc3_.data.heroInfo.statuesUnlocked);
         _loc3_.data.heroInfo.statuesUnlocked = [_loc3_.data.heroInfo.statuesUnlocked,encryptValue(String(_loc3_.data.heroInfo.statuesUnlocked))];
         _loc3_.data.heroInfo.mapItems = cloneNDArray(HeroInfo.mapItems);
         convertClassesND(_loc3_.data.heroInfo.mapItems);
         _loc3_.data.heroInfo.mapItems = [_loc3_.data.heroInfo.mapItems,encryptValue(String(_loc3_.data.heroInfo.mapItems))];
         _loc3_.data.heroInfo.bossesKilled = cloneNDArray(HeroInfo.bossesKilled);
         convertClassesND(_loc3_.data.heroInfo.bossesKilled);
         _loc3_.data.heroInfo.bossesKilled = [_loc3_.data.heroInfo.bossesKilled,encryptValue(String(_loc3_.data.heroInfo.bossesKilled))];
         _loc3_.data.heroInfo.gatesUnlocked = cloneNDArray(HeroInfo.gatesUnlocked);
         convertClassesND(_loc3_.data.heroInfo.gatesUnlocked);
         _loc3_.data.heroInfo.gatesUnlocked = [_loc3_.data.heroInfo.gatesUnlocked,encryptValue(String(_loc3_.data.heroInfo.gatesUnlocked))];
         _loc3_.data.invEggs = cloneNDArray(Eggs.invEggs);
         convertClassesND(_loc3_.data.invEggs);
         _loc3_.data.invEggs = [_loc3_.data.invEggs,encryptValue(String(_loc3_.data.invEggs))];
         _loc3_.data.eggArr = clone2DArray(Eggs.eggArr);
         convertClasses2D(_loc3_.data.eggArr);
         _loc3_.data.eggArr = [_loc3_.data.eggArr,encryptValue(String(_loc3_.data.eggArr))];
         _loc3_.data.petInfo = new Object();
         _loc3_.data.petInfo.petArr = clone2DArray(PetInfo.petArr);
         convertClasses2D(_loc3_.data.petInfo.petArr);
         if(PetInfo.Obj != null)
         {
            _loc5_ = 0;
            while(_loc5_ < PetInfo.petArr.length)
            {
               if(PetInfo.petArr[_loc5_][0] == true)
               {
                  _loc3_.data.petInfo.petArr[_loc5_][3] = PetInfo.Obj.lvl;
                  _loc3_.data.petInfo.petArr[_loc5_][4] = PetInfo.Obj.HP;
                  _loc3_.data.petInfo.petArr[_loc5_][5] = PetInfo.Obj.EXP;
                  break;
               }
               _loc5_++;
            }
         }
         _loc3_.data.petInfo.petArr = [_loc3_.data.petInfo.petArr,encryptValue(String(_loc3_.data.petInfo.petArr))];
         _loc3_.data.petInfo.deadPets = clone2DArray(PetInfo.deadPets);
         convertClasses2D(_loc3_.data.petInfo.deadPets);
         _loc3_.data.petInfo.deadPets = [_loc3_.data.petInfo.deadPets,encryptValue(String(_loc3_.data.petInfo.deadPets))];
         _loc3_.data.petInfo.temperment = PetInfo.temperment;
         _loc3_.data.mapObj = [getQualifiedClassName(Map.mapRef),encryptValue(getQualifiedClassName(Map.mapRef))];
         _loc3_.data.heroX = [HeroInfo.Obj.xtile,encryptValue(String(HeroInfo.Obj.xtile))];
         _loc3_.data.heroY = [HeroInfo.Obj.ytile,encryptValue(String(HeroInfo.Obj.ytile))];
         _loc3_.data.curTime = [Time.curTime,encryptValue(String(Time.curTime))];
         _loc3_.data.heroInfo.hasPremiumItems = [HeroInfo.hasPremiumItems,encryptValue(String(HeroInfo.hasPremiumItems))];
         _loc3_.data.heroInfo.IntroMap1 = [HeroInfo.IntroMap1,encryptValue(String(HeroInfo.IntroMap1))];
         _loc3_.data.heroInfo.IntroMap2 = [HeroInfo.IntroMap2,encryptValue(String(HeroInfo.IntroMap2))];
         _loc3_.data.heroInfo.IntroMap2Stick = [HeroInfo.IntroMap2Stick,encryptValue(String(HeroInfo.IntroMap2Stick))];
         _loc3_.data.heroInfo.IntroMap2Equip = [HeroInfo.IntroMap2Equip,encryptValue(String(HeroInfo.IntroMap2Equip))];
         _loc3_.data.heroInfo.IntroMap3 = [HeroInfo.IntroMap3,encryptValue(String(HeroInfo.IntroMap3))];
         _loc3_.data.heroInfo.tutEgg = [HeroInfo.tutEgg,encryptValue(String(HeroInfo.tutEgg))];
         _loc3_.data.heroInfo.tutLevelUp = [HeroInfo.tutLevelUp,encryptValue(String(HeroInfo.tutLevelUp))];
         _loc3_.data.heroInfo.IntroMap4 = [HeroInfo.IntroMap4,encryptValue(String(HeroInfo.IntroMap4))];
         _loc3_.data.heroInfo.tutPetDeath = [HeroInfo.tutPetDeath,encryptValue(String(HeroInfo.tutPetDeath))];
         _loc3_.data.heroInfo.IntroMap5 = [HeroInfo.IntroMap5,encryptValue(String(HeroInfo.IntroMap5))];
         _loc3_.data.heroInfo.IntroMap5FirstOre = [HeroInfo.IntroMap5FirstOre,encryptValue(String(HeroInfo.IntroMap5FirstOre))];
         _loc3_.data.heroInfo.IntroMap5SigilSpeech = [HeroInfo.IntroMap5SigilSpeech,encryptValue(String(HeroInfo.IntroMap5SigilSpeech))];
         _loc3_.data.heroInfo.IntroMap5SigilQuests = [HeroInfo.IntroMap5SigilQuests,encryptValue(String(HeroInfo.IntroMap5SigilQuests))];
         _loc3_.data.heroInfo.IntroMap5SigilBossQuest = [HeroInfo.IntroMap5SigilBossQuest,encryptValue(String(HeroInfo.IntroMap5SigilBossQuest))];
         _loc3_.data.heroInfo.IntroStable = [HeroInfo.IntroStable,encryptValue(String(HeroInfo.IntroStable))];
         _loc3_.data.heroInfo.IntroPetRes = [HeroInfo.IntroPetRes,encryptValue(String(HeroInfo.IntroPetRes))];
         _loc3_.data.heroInfo.IntroTeleport = [HeroInfo.IntroTeleport,encryptValue(String(HeroInfo.IntroTeleport))];
         _loc3_.data.heroInfo.IntroMeanie = [HeroInfo.IntroMeanie,encryptValue(String(HeroInfo.IntroMeanie))];
         _loc3_.data.heroInfo.IntroTown = [HeroInfo.IntroTown,encryptValue(String(HeroInfo.IntroTown))];
         _loc3_.data.heroInfo.IntroArea2Map5 = [HeroInfo.IntroArea2Map5,encryptValue(String(HeroInfo.IntroArea2Map5))];
         _loc3_.data.heroInfo.IntroTalisman = [HeroInfo.IntroTalisman,encryptValue(String(HeroInfo.IntroTalisman))];
         _loc3_.data.heroInfo.endGameSpeech = [HeroInfo.endGameSpeech,encryptValue(String(HeroInfo.endGameSpeech))];
         _loc3_.data.heroInfo.hasBloodOfCrius = [HeroInfo.hasBloodOfCrius,encryptValue(String(HeroInfo.hasBloodOfCrius))];
         _loc3_.data.heroInfo.hasBloodOfOceanus = [HeroInfo.hasBloodOfOceanus,encryptValue(String(HeroInfo.hasBloodOfOceanus))];
         _loc3_.data.heroInfo.hasBloodOfCronus = [HeroInfo.hasBloodOfCronus,encryptValue(String(HeroInfo.hasBloodOfCronus))];
         _loc3_.data.heroInfo.hasBloodOfIapetus = [HeroInfo.hasBloodOfIapetus,encryptValue(String(HeroInfo.hasBloodOfIapetus))];
         _loc3_.data.heroInfo.hasBloodOfGaea = [HeroInfo.hasBloodOfGaea,encryptValue(String(HeroInfo.hasBloodOfGaea))];
         _loc3_.data.heroInfo.hasBloodOfCoeus = [HeroInfo.hasBloodOfCoeus,encryptValue(String(HeroInfo.hasBloodOfCoeus))];
         _loc3_.data.heroInfo.hasBloodOfHyperion = [HeroInfo.hasBloodOfHyperion,encryptValue(String(HeroInfo.hasBloodOfHyperion))];
         if(!AGI.agi.isLoggedIn())
         {
            _loc6_ = _loc3_.flush();
            if(_loc6_ == "flushed")
            {
               AGI.steamSyncSaves();
               if(!param2)
               {
                  Save.endSave();
               }
            }
            else
            {
               AlertBox.addAlert(Interface.MC,250,"Error saving game: " + _loc6_,null);
            }
            if(param2)
            {
               _loc7_ = new intAutoSaveTxt();
               Interface.MC.addChild(_loc7_);
               _loc7_.saveTxt.text = "- Game Saved -";
               _loc7_.x = Math.round((Main.stageRef.stageWidth - 720) / 2);
               _loc7_.y = 12;
               _loc7_.alpha = 0;
               new TweenMax(_loc7_,0.5,{
                  "alpha":1,
                  "yoyo":true,
                  "delay":1,
                  "repeat":1,
                  "repeatDelay":0.5,
                  "onComplete":Game.removeAutoSave,
                  "onCompleteParams":[_loc7_]
               });
            }
         }
         else
         {
            AGI.saveGame(_loc4_,_loc3_.data);
         }
      }
      
      public static function getFullDate() : String
      {
         var _loc1_:Date = new Date();
         var _loc2_:Array = new Array("Jan","Feb","Mar","Apr","May","Jun","Jul","Aug","Sep","Oct","Nov","Dec");
         var _loc3_:* = _loc2_[_loc1_.getMonth()] + " " + _loc1_.getDate() + ", " + _loc1_.getFullYear() + " " + _loc1_.getHours() + ":";
         if(_loc1_.getMinutes() < 10)
         {
            _loc3_ += "0" + _loc1_.getMinutes();
         }
         else
         {
            _loc3_ += "" + _loc1_.getMinutes();
         }
         if(_loc1_.getHours() < 12)
         {
            _loc3_ += " AM";
         }
         else
         {
            _loc3_ += " PM";
         }
         return _loc3_;
      }
      
      public static function clone2DArray(param1:Array) : Array
      {
         var clone:Function = null;
         var array:Array = param1;
         clone = function(param1:*, param2:int, param3:Array):Boolean
         {
            param3[param2] = (param1 as Array).concat();
            return true;
         };
         var rArray:Array = array.concat();
         rArray.forEach(clone);
         return rArray;
      }
      
      public static function cloneNDArray(param1:Array) : Array
      {
         var isArray:Function = null;
         var i:int = 0;
         var array:Array = param1;
         isArray = function(param1:*, param2:int, param3:Array):Boolean
         {
            return param1 is Array;
         };
         var rArray:* = array.concat();
         if(array.some(isArray))
         {
            i = 0;
            while(i < rArray.length)
            {
               if(rArray[i] is Array)
               {
                  rArray[i] = cloneNDArray(rArray[i]);
               }
               i++;
            }
         }
         return rArray;
      }
      
      private static function convertClassesND(param1:Array) : *
      {
         var _loc3_:uint = 0;
         var _loc2_:uint = 0;
         while(_loc2_ < param1.length)
         {
            if(param1[_loc2_] != null && param1[_loc2_] != "null")
            {
               if(param1[_loc2_] is Array)
               {
                  _loc3_ = 0;
                  while(_loc3_ < param1[_loc2_].length)
                  {
                     if(typeof param1[_loc2_][_loc3_] == "object")
                     {
                        param1[_loc2_][_loc3_] = getQualifiedClassName(param1[_loc2_][_loc3_]);
                     }
                     _loc3_++;
                  }
               }
               else
               {
                  param1[_loc2_] = getQualifiedClassName(param1[_loc2_]);
               }
            }
            _loc2_++;
         }
      }
      
      private static function convertClasses2D(param1:Array) : *
      {
         var _loc3_:uint = 0;
         var _loc4_:uint = 0;
         var _loc2_:uint = 0;
         while(_loc2_ < param1.length)
         {
            _loc3_ = 0;
            while(_loc3_ < param1[_loc2_].length)
            {
               if(param1[_loc2_][_loc3_] != null && param1[_loc2_][_loc3_] != "null")
               {
                  if(param1[_loc2_][_loc3_] is Array)
                  {
                     param1[_loc2_][_loc3_] = cloneNDArray(param1[_loc2_][_loc3_]);
                     _loc4_ = 0;
                     while(_loc4_ < param1[_loc2_][_loc3_].length)
                     {
                        if(typeof param1[_loc2_][_loc3_][_loc4_] == "object")
                        {
                           param1[_loc2_][_loc3_][_loc4_] = getQualifiedClassName(param1[_loc2_][_loc3_][_loc4_]);
                        }
                        _loc4_++;
                     }
                  }
                  else if(typeof param1[_loc2_][_loc3_] == "object")
                  {
                     param1[_loc2_][_loc3_] = getQualifiedClassName(param1[_loc2_][_loc3_]);
                  }
               }
               _loc3_++;
            }
            _loc2_++;
         }
      }
      
      public static function encryptValue(param1:String) : String
      {
         var _loc2_:String = "LikwidSaltShabadoo";
         return Hash.SHA1(param1 + _loc2_);
      }
      
      public static function compareEncrypted(param1:String, param2:String) : *
      {
         var _loc3_:String = "LikwidSaltShabadoo";
         if(param2 != Hash.SHA1(param1 + _loc3_))
         {
            Load.badLoad = true;
         }
      }
      
      public static function togglePaused() : *
      {
         if(isPaused == false)
         {
            Interface.addPauseOverlay();
            isPaused = true;
            pauseAnimations();
            Time.globalTimer.pause();
         }
         else
         {
            Interface.removePauseOverlay();
            isPaused = false;
            unpauseAnimations();
            Time.globalTimer.play();
         }
      }
      
      private static function pauseAnimations() : *
      {
         pauseHero("pause");
         pausePet("pause");
         pauseEnemies("pause");
         pauseAttackIcons("pause");
         pauseEffects("pause");
         pauseSpells("pause");
         pauseProjectiles("pause");
         pauseInterface("pause");
      }
      
      private static function unpauseAnimations() : *
      {
         pauseHero("play");
         pausePet("play");
         pauseEnemies("play");
         pauseAttackIcons("play");
         pauseEffects("play");
         pauseSpells("play");
         pauseProjectiles("play");
         pauseInterface("play");
      }
      
      private static function pauseHero(param1:String) : *
      {
         var _loc2_:* = param1;
         Hero.regenTimer[_loc2_]();
         if(HeroInfo.Obj.invulnerableTimer)
         {
            HeroInfo.Obj.invulnerableTimer[_loc2_]();
         }
         if(HeroInfo.Obj.attackCoolTimer != null)
         {
            HeroInfo.Obj.attackCoolTimer[_loc2_]();
         }
      }
      
      private static function pausePet(param1:String) : *
      {
         var _loc3_:uint = 0;
         var _loc2_:* = param1;
         if(PetInfo.Obj != null)
         {
            if(PetInfo.Obj.attackCoolTimer != null)
            {
               PetInfo.Obj.attackCoolTimer[_loc2_]();
            }
         }
         if(Map.pets.length > 0)
         {
            _loc3_ = 0;
            while(_loc3_ < Map.pets.length)
            {
               if(_loc2_ == "pause")
               {
                  Map.pets[_loc3_].charMC.char.stop();
               }
               else
               {
                  Map.pets[_loc3_].charMC.char.play();
               }
               _loc3_++;
            }
         }
      }
      
      private static function pauseEnemies(param1:String) : *
      {
         var _loc2_:* = param1;
         var _loc3_:Number = 0;
         while(_loc3_ < Map.enemyArr.length)
         {
            if(_loc2_ == "pause")
            {
               Map.enemyArr[_loc3_].charMC.char.stop();
            }
            else
            {
               Map.enemyArr[_loc3_].charMC.char.play();
            }
            if(Map.enemyArr[_loc3_].attackCoolTimer != null)
            {
               Map.enemyArr[_loc3_].attackCoolTimer[_loc2_]();
            }
            if(Map.enemyArr[_loc3_].stunTimer != null)
            {
               Map.enemyArr[_loc3_].stunTimer[_loc2_]();
            }
            if(Map.enemyArr[_loc3_].frozenTimer != null)
            {
               Map.enemyArr[_loc3_].frozenTimer[_loc2_]();
            }
            if(Map.enemyArr[_loc3_].poisonTimer != null)
            {
               Map.enemyArr[_loc3_].poisonTimer[_loc2_]();
            }
            if(Map.enemyArr[_loc3_].slowTimer != null)
            {
               Map.enemyArr[_loc3_].slowTimer[_loc2_]();
            }
            _loc3_++;
         }
         var _loc4_:Number = 0;
         while(_loc4_ < Enemy.respawnArr.length)
         {
            Enemy.respawnArr[_loc4_][_loc2_]();
            _loc4_++;
         }
      }
      
      private static function pauseAttackIcons(param1:String) : *
      {
         var _loc2_:* = param1;
         var _loc3_:uint = 0;
         while(_loc3_ < Interface.attackIcons.length)
         {
            if(Interface.attackIcons[_loc3_] != null && Interface.attackIcons[_loc3_].cooldownTimer != null)
            {
               Interface.attackIcons[_loc3_].cooldownTimer[_loc2_]();
            }
            _loc3_++;
         }
      }
      
      private static function pauseEffects(param1:String) : *
      {
         var _loc2_:* = param1;
         if(HeroInfo.Obj.stunTimer != null)
         {
            HeroInfo.Obj.stunTimer[_loc2_]();
         }
         if(PetInfo.Obj != null && PetInfo.Obj.stunTimer != null)
         {
            PetInfo.Obj.stunTimer[_loc2_]();
         }
         if(HeroInfo.Obj.frozenTimer != null)
         {
            HeroInfo.Obj.frozenTimer[_loc2_]();
         }
         if(PetInfo.Obj != null && PetInfo.Obj.frozenTimer != null)
         {
            PetInfo.Obj.frozenTimer[_loc2_]();
         }
         if(HeroInfo.Obj.poisonTimer != null)
         {
            HeroInfo.Obj.poisonTimer[_loc2_]();
         }
         if(PetInfo.Obj != null && PetInfo.Obj.poisonTimer != null)
         {
            PetInfo.Obj.poisonTimer[_loc2_]();
         }
         if(HeroInfo.Obj.slowTimer != null)
         {
            HeroInfo.Obj.slowTimer[_loc2_]();
         }
         if(PetInfo.Obj != null && PetInfo.Obj.slowTimer != null)
         {
            PetInfo.Obj.slowTimer[_loc2_]();
         }
      }
      
      private static function pauseSpells(param1:String) : *
      {
         var _loc3_:uint = 0;
         var _loc4_:uint = 0;
         var _loc2_:* = param1;
         if(FireSprite.spriteArr != null && FireSprite.spriteArr.length > 0)
         {
            _loc3_ = 0;
            while(_loc3_ < FireSprite.spriteArr.length)
            {
               FireSprite.spriteArr[_loc3_].moveTween[_loc2_]();
               FireSprite.spriteArr[_loc3_].removeTimer[_loc2_]();
               _loc3_++;
            }
         }
         if(Miasma.miasmaTimer != null)
         {
            Miasma.miasmaTimer[_loc2_]();
         }
         if(PolarBurst.polarBurstTimer != null)
         {
            PolarBurst.polarBurstTimer[_loc2_]();
         }
         if(ThunderDome.thunderTimer != null)
         {
            ThunderDome.thunderTimer[_loc2_]();
         }
         if(HeroInfo.Obj.boosted == true)
         {
            Boost.boostTimer[_loc2_]();
         }
         if(LightningTrap.traps.length > 0)
         {
            _loc4_ = 0;
            while(_loc4_ < LightningTrap.traps.length)
            {
               LightningTrap.traps[_loc4_][2][_loc2_]();
               _loc4_++;
            }
         }
      }
      
      private static function pauseProjectiles(param1:String) : *
      {
         var _loc2_:* = param1;
         var _loc3_:uint = 0;
         while(_loc3_ < Map.projectiles.length)
         {
            if(Map.projectiles[_loc3_].MC.returnTween != null)
            {
               Map.projectiles[_loc3_].MC.returnTween[_loc2_]();
            }
            if(param1 == "pause")
            {
               Map.projectiles[_loc3_].projectileMC.stop();
               Map.projectiles[_loc3_].shadowMC.stop();
            }
            else
            {
               Map.projectiles[_loc3_].projectileMC.play();
               Map.projectiles[_loc3_].shadowMC.play();
            }
            _loc3_++;
         }
      }
      
      private static function pauseInterface(param1:String) : *
      {
         var _loc2_:* = param1;
         var _loc3_:uint = 0;
         while(_loc3_ < Notifications.notificationArr.length)
         {
            if(Notifications.notificationArr[_loc3_].fadeTween != null)
            {
               Notifications.notificationArr[_loc3_].fadeTween[_loc2_]();
            }
            if(Notifications.notificationArr[_loc3_].slideTween != null)
            {
               Notifications.notificationArr[_loc3_].slideTween[_loc2_]();
            }
            _loc3_++;
         }
      }
      
      public static function toggleMaterialSpawn() : *
      {
         allowMaterialSpawn = true;
      }
   }
}

