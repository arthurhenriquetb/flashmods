package Interfaces
{
   import Armor.Arms.*;
   import Armor.Helmets.*;
   import Armor.Legs.*;
   import Armor.Torsos.*;
   import Attacks.*;
   import Enemies.*;
   import Items.*;
   import Maps.Area1.Map1;
   import Quests.*;
   import Shields.*;
   import Spells.*;
   import Weapons.*;
   import Weapons.Clubs.*;
   import Weapons.Daggers.*;
   import Weapons.Hands.*;
   import Weapons.Ranged.*;
   import Weapons.Staves.*;
   import Weapons.Swords.*;
   import com.greensock.TweenMax;
   import flash.display.MovieClip;
   import flash.display.StageQuality;
   import flash.events.MouseEvent;
   import flash.net.SharedObject;
   import flash.utils.getDefinitionByName;
   
   public class Load extends InGame
   {
      
      public static var MC:MovieClip;
      
      public static var BG:MovieClip;
      
      private static var scrollBarMC:MovieClip;
      
      public static var slotMC:MovieClip;
      
      private static var saveData:*;
      
      public static var interfaceName:String = "Load Game";
      
      public static var interfaceBG:Class = intGameLoadBG;
      
      public static var badLoad:Boolean = false;
      
      public function Load()
      {
         super();
      }
      
      public static function showInterface(param1:MouseEvent = null) : void
      {
         badLoad = false;
         addInterfaceBG(Load);
         addBG();
         addLoadSlots();
         addScrollPane();
         addCloseButton();
      }
      
      private static function addBG() : *
      {
         MC.y -= 45;
         MC.x -= 140;
      }
      
      private static function addLoadSlots() : *
      {
         var _loc1_:uint = 0;
         slotMC = new MovieClip();
         MC.addChild(slotMC);
         slotMC.x = 35;
         slotMC.y = 55;
         if(AGI.agi.isLoggedIn())
         {
            if(AGI.doesSaveExist("c2SaveAuto"))
            {
               new LoadSlotAGI(0,true);
            }
         }
         else
         {
            if(SharedObject.getLocal("c2SaveAuto") != null)
            {
               new LoadSlot(0,true);
            }
            _loc1_ = 1;
            while(_loc1_ < 4)
            {
               new LoadSlot(_loc1_);
               _loc1_++;
            }
         }
      }
      
      private static function addScrollPane() : *
      {
         scrollBarMC = new scrollPaneMC();
         MC.addChild(scrollBarMC);
         scrollBarMC.scrollMC.setSize(595,345);
         scrollBarMC.scrollMC.source = slotMC;
         scrollBarMC.x = 28;
         scrollBarMC.y = 50;
      }
      
      public static function loadGame(param1:Object, param2:SharedObject = null, param3:Boolean = false) : *
      {
         if(TitleLoad.MC != null)
         {
            TitleLoad.closeInterface();
         }
         saveData = param1;
         loadHeroStats();
         loadPetStats();
         loadInventory();
         loadEquipment();
         loadQuickSlots();
         loadSkillsAndAttacks();
         loadQuestInfo();
         loadTeleportAreas();
         loadStatuesUnlocked();
         loadEggs();
         loadBossesKilled();
         loadItemsCrafted();
         loadGatesUnlocked();
         loadTutorialData();
         loadMapItems();
         Game.compareEncrypted(saveData.mapObj[0],saveData.mapObj[1]);
         Game.compareEncrypted(saveData.heroX[0],saveData.heroX[1]);
         Game.compareEncrypted(saveData.heroY[0],saveData.heroY[1]);
         Game.compareEncrypted(saveData.curTime[0],saveData.curTime[1]);
         if(Eggs.eggCheckTimer != null)
         {
            Eggs.eggCheckTimer.kill();
         }
         if(Time.globalTimer != null)
         {
            Time.globalTimer.kill();
         }
         Eggs.eggCheckTimer = new TweenMax(Main.stageRef,60,{
            "repeat":-1,
            "onComplete":Eggs.checkEggs,
            "onRepeat":Eggs.checkEggs
         });
         Time.globalTimer = new TweenMax(Main.stageRef,Time.timeInterval,{
            "repeat":-1,
            "onComplete":Time.startTimer,
            "onRepeat":Time.startTimer
         });
         if(badLoad)
         {
            AlertBox.addAlert(Main.MC,250,"ERROR: This saved game file has been edited by an un-authorized source. Nice try :)",null);
         }
         else
         {
            if(!HeroInfo.hasPremiumItems)
            {
               HeroInfo.addPremiumContent();
            }
            AGI.agi.hideLoginStatus();
            Main.stageRef.quality = StageQuality.MEDIUM;
            if(Game.isPaused)
            {
               Game.togglePaused();
            }
            Time.curTime = saveData.curTime[0];
            if(TitleScreen.MC != null && Main.MC.contains(TitleScreen.MC))
            {
               Main.MC.removeChild(TitleScreen.MC);
               TitleScreen.MC = null;
            }
            if(Eggs.eggCheckTimer != null)
            {
               Eggs.eggCheckTimer.kill();
            }
            if(Time.globalTimer != null)
            {
               Time.globalTimer.kill();
            }
            Eggs.eggCheckTimer = new TweenMax(Main.stageRef,60,{
               "repeat":-1,
               "onComplete":Eggs.checkEggs,
               "onRepeat":Eggs.checkEggs
            });
            Time.globalTimer = new TweenMax(Main.stageRef,Time.timeInterval,{
               "repeat":-1,
               "onComplete":Time.startTimer,
               "onRepeat":Time.startTimer
            });
            if(param3)
            {
               TitleScreen.applyNGPlusReset();
               Map.getMap(Map1,-99,-99,true);
               Game.saveProgress(null,true);
            }
            else
            {
               Map.getMap(getDefinitionByName(saveData.mapObj[0]),saveData.heroX[0],saveData.heroY[0]);
            }
            if(param2 != null)
            {
               param2.close();
            }
            Main.stageRef.focus = Main.stageRef;
         }
      }
      
      private static function loadHeroStats() : *
      {
         Game.compareEncrypted(saveData.heroInfo.charName[0],saveData.heroInfo.charName[1]);
         HeroInfo.charName = saveData.heroInfo.charName[0];
         Game.compareEncrypted(saveData.heroInfo.lvl[0],saveData.heroInfo.lvl[1]);
         HeroInfo.lvl = saveData.heroInfo.lvl[0];
         if(saveData.heroInfo.ngPlusLevel == null)
         {
            HeroInfo.ngPlusLevel = 0;
         }
         else
         {
            Game.compareEncrypted(saveData.heroInfo.ngPlusLevel[0],saveData.heroInfo.ngPlusLevel[1]);
            HeroInfo.ngPlusLevel = saveData.heroInfo.ngPlusLevel[0];
         }
         if(saveData.heroInfo.gameCompleted == null)
         {
            HeroInfo.gameCompleted = false;
         }
         else
         {
            Game.compareEncrypted(saveData.heroInfo.gameCompleted[0],saveData.heroInfo.gameCompleted[1]);
            HeroInfo.gameCompleted = saveData.heroInfo.gameCompleted[0];
         }
         Game.compareEncrypted(saveData.heroInfo.HP[0],saveData.heroInfo.HP[1]);
         HeroInfo.HP = saveData.heroInfo.HP[0];
         if(HeroInfo.HP <= 0)
         {
            HeroInfo.HP = 1;
         }
         Game.compareEncrypted(saveData.heroInfo.MP[0],saveData.heroInfo.MP[1]);
         HeroInfo.MP = saveData.heroInfo.MP[0];
         Game.compareEncrypted(saveData.heroInfo.EXP[0],saveData.heroInfo.EXP[1]);
         HeroInfo.EXP = saveData.heroInfo.EXP[0];
         Game.compareEncrypted(saveData.heroInfo.STR[0],saveData.heroInfo.STR[1]);
         HeroInfo.STR = saveData.heroInfo.STR[0];
         HeroInfo.weapSTR = 0;
         Game.compareEncrypted(saveData.heroInfo.DEF[0],saveData.heroInfo.DEF[1]);
         HeroInfo.DEF = saveData.heroInfo.DEF[0];
         Game.compareEncrypted(saveData.heroInfo.AGI[0],saveData.heroInfo.AGI[1]);
         HeroInfo.AGI = saveData.heroInfo.AGI[0];
         Game.compareEncrypted(saveData.heroInfo.MAG[0],saveData.heroInfo.MAG[1]);
         HeroInfo.MAG = saveData.heroInfo.MAG[0];
         Game.compareEncrypted(saveData.heroInfo.upgradePoints[0],saveData.heroInfo.upgradePoints[1]);
         HeroInfo.upgradePoints = saveData.heroInfo.upgradePoints[0];
         Game.compareEncrypted(saveData.heroInfo.skillPoints[0],saveData.heroInfo.skillPoints[1]);
         HeroInfo.skillPoints = saveData.heroInfo.skillPoints[0];
         Game.compareEncrypted(saveData.heroInfo.gold[0],saveData.heroInfo.gold[1]);
         HeroInfo.gold = saveData.heroInfo.gold[0];
         Game.compareEncrypted(saveData.heroInfo.hasPremiumItems[0],saveData.heroInfo.hasPremiumItems[1]);
         HeroInfo.hasPremiumItems = saveData.heroInfo.hasPremiumItems[0];
      }
      
      private static function loadPetStats() : *
      {
         var _loc1_:uint = 0;
         Game.compareEncrypted(String(saveData.petInfo.petArr[0]),saveData.petInfo.petArr[1]);
         Game.compareEncrypted(String(saveData.petInfo.deadPets[0]),saveData.petInfo.deadPets[1]);
         PetInfo.petArr = new Array();
         _loc1_ = 0;
         while(_loc1_ < saveData.petInfo.petArr[0].length)
         {
            PetInfo.petArr[_loc1_] = new Array();
            PetInfo.petArr[_loc1_].push(saveData.petInfo.petArr[0][_loc1_][0]);
            PetInfo.petArr[_loc1_].push(getDefinitionByName(saveData.petInfo.petArr[0][_loc1_][1]));
            PetInfo.petArr[_loc1_].push(saveData.petInfo.petArr[0][_loc1_][2]);
            PetInfo.petArr[_loc1_].push(saveData.petInfo.petArr[0][_loc1_][3]);
            PetInfo.petArr[_loc1_].push(saveData.petInfo.petArr[0][_loc1_][4]);
            PetInfo.petArr[_loc1_].push(saveData.petInfo.petArr[0][_loc1_][5]);
            _loc1_++;
         }
         PetInfo.deadPets = new Array();
         _loc1_ = 0;
         while(_loc1_ < saveData.petInfo.deadPets[0].length)
         {
            PetInfo.deadPets[_loc1_] = new Array();
            PetInfo.deadPets[_loc1_].push(getDefinitionByName(saveData.petInfo.deadPets[0][_loc1_][0]));
            PetInfo.deadPets[_loc1_].push(saveData.petInfo.deadPets[0][_loc1_][1]);
            PetInfo.deadPets[_loc1_].push(saveData.petInfo.deadPets[0][_loc1_][2]);
            PetInfo.deadPets[_loc1_].push(saveData.petInfo.deadPets[0][_loc1_][3]);
            PetInfo.deadPets[_loc1_].push(saveData.petInfo.deadPets[0][_loc1_][4]);
            PetInfo.deadPets[_loc1_].push(saveData.petInfo.deadPets[0][_loc1_][5]);
            _loc1_++;
         }
         PetInfo.temperment = saveData.petInfo.temperment;
      }
      
      private static function loadInventory() : *
      {
         var _loc4_:* = 0;
         var _loc1_:Array = new Array(saveData.heroInfo.inventoryEquipment,saveData.heroInfo.inventoryItems,saveData.heroInfo.inventoryMaterials,saveData.heroInfo.inventoryPremium);
         var _loc2_:Array = new Array("equipment","items","materials","premium");
         HeroInfo.inventoryEquipment = new Array();
         HeroInfo.inventoryItems = new Array();
         HeroInfo.inventoryMaterials = new Array();
         HeroInfo.inventoryPremium = new Array();
         Game.compareEncrypted(String(saveData.heroInfo.inventoryEquipment[0]),saveData.heroInfo.inventoryEquipment[1]);
         Game.compareEncrypted(String(saveData.heroInfo.inventoryItems[0]),saveData.heroInfo.inventoryItems[1]);
         Game.compareEncrypted(String(saveData.heroInfo.inventoryMaterials[0]),saveData.heroInfo.inventoryMaterials[1]);
         Game.compareEncrypted(String(saveData.heroInfo.inventoryPremium[0]),saveData.heroInfo.inventoryPremium[1]);
         var _loc3_:uint = 0;
         while(_loc3_ < _loc1_.length)
         {
            _loc4_ = 0;
            while(_loc4_ < _loc1_[_loc3_][0].length)
            {
               if(_loc2_[_loc3_] == "equipment")
               {
                  HeroInfo.inventoryEquipment[_loc4_] = new Array();
                  HeroInfo.inventoryEquipment[_loc4_][0] = getDefinitionByName(_loc1_[_loc3_][0][_loc4_][0]);
                  HeroInfo.inventoryEquipment[_loc4_][1] = _loc1_[_loc3_][0][_loc4_][1];
                  if(_loc1_[_loc3_][0][_loc4_][2] != null)
                  {
                     HeroInfo.inventoryEquipment[_loc4_][2] = getDefinitionByName(_loc1_[_loc3_][0][_loc4_][2]);
                  }
               }
               else if(_loc2_[_loc3_] == "items")
               {
                  HeroInfo.inventoryItems[_loc4_] = new Array();
                  HeroInfo.inventoryItems[_loc4_][0] = getDefinitionByName(_loc1_[_loc3_][0][_loc4_][0]);
                  HeroInfo.inventoryItems[_loc4_][1] = _loc1_[_loc3_][0][_loc4_][1];
                  if(_loc1_[_loc3_][0][_loc4_][2] != null)
                  {
                     HeroInfo.inventoryItems[_loc4_][2] = getDefinitionByName(_loc1_[_loc3_][0][_loc4_][2]);
                  }
               }
               else if(_loc2_[_loc3_] == "materials")
               {
                  HeroInfo.inventoryMaterials[_loc4_] = new Array();
                  HeroInfo.inventoryMaterials[_loc4_][0] = getDefinitionByName(_loc1_[_loc3_][0][_loc4_][0]);
                  HeroInfo.inventoryMaterials[_loc4_][1] = _loc1_[_loc3_][0][_loc4_][1];
                  if(_loc1_[_loc3_][0][_loc4_][2] != null)
                  {
                     HeroInfo.inventoryMaterials[_loc4_][2] = getDefinitionByName(_loc1_[_loc3_][0][_loc4_][2]);
                  }
               }
               else if(_loc2_[_loc3_] == "premium")
               {
                  HeroInfo.inventoryPremium[_loc4_] = new Array();
                  HeroInfo.inventoryPremium[_loc4_][0] = getDefinitionByName(_loc1_[_loc3_][0][_loc4_][0]);
                  HeroInfo.inventoryPremium[_loc4_][1] = _loc1_[_loc3_][0][_loc4_][1];
                  if(_loc1_[_loc3_][0][_loc4_][2] != null)
                  {
                     HeroInfo.inventoryPremium[_loc4_][2] = getDefinitionByName(_loc1_[_loc3_][0][_loc4_][2]);
                  }
               }
               _loc4_++;
            }
            _loc3_++;
         }
         Game.compareEncrypted(saveData.heroInfo.petBloodNum[0],saveData.heroInfo.petBloodNum[1]);
         HeroInfo.petBloodNum = saveData.heroInfo.petBloodNum[0];
         _loc4_ = 0;
         while(_loc4_ < HeroInfo.inventoryPremium.length)
         {
            (HeroInfo.inventoryPremium[_loc4_][0].itemCategory == 1 ? HeroInfo.inventoryItems : HeroInfo.inventoryEquipment).push(HeroInfo.inventoryPremium[_loc4_]);
            _loc4_++;
         }
         HeroInfo.inventoryPremium = [];
      }
      
      private static function loadEquipment() : *
      {
         var _loc1_:uint = 0;
         HeroInfo.cellanCosmetics = {};
         var _loc2_:* = saveData.heroInfo.cellanCosmetics;
         if(_loc2_)
         {
            var _loc3_:* = _loc2_["weapon"];
            if(_loc3_)
            {
               if(_loc3_ != "null")
               {
                  if(_loc3_ != "void")
                  {
                     HeroInfo.cellanCosmetics["weapon"] = getDefinitionByName(_loc3_);
                  }
               }
            }
            _loc3_ = _loc2_["shield"];
            if(_loc3_)
            {
               if(_loc3_ != "null")
               {
                  if(_loc3_ != "void")
                  {
                     HeroInfo.cellanCosmetics["shield"] = getDefinitionByName(_loc3_);
                  }
               }
            }
            _loc3_ = _loc2_["armorHelmet"];
            if(_loc3_)
            {
               if(_loc3_ != "null")
               {
                  if(_loc3_ != "void")
                  {
                     HeroInfo.cellanCosmetics["armorHelmet"] = getDefinitionByName(_loc3_);
                  }
               }
            }
            _loc3_ = _loc2_["armorTorso"];
            if(_loc3_)
            {
               if(_loc3_ != "null")
               {
                  if(_loc3_ != "void")
                  {
                     HeroInfo.cellanCosmetics["armorTorso"] = getDefinitionByName(_loc3_);
                  }
               }
            }
            _loc3_ = _loc2_["armorArms"];
            if(_loc3_)
            {
               if(_loc3_ != "null")
               {
                  if(_loc3_ != "void")
                  {
                     HeroInfo.cellanCosmetics["armorArms"] = getDefinitionByName(_loc3_);
                  }
               }
            }
            _loc3_ = _loc2_["armorLegs"];
            if(_loc3_)
            {
               if(_loc3_ != "null")
               {
                  if(_loc3_ != "void")
                  {
                     HeroInfo.cellanCosmetics["armorLegs"] = getDefinitionByName(_loc3_);
                  }
               }
            }
         }
         if(_loc2_)
         {
            _loc3_ = _loc2_["hidden_weapon"];
            if(_loc3_)
            {
               if(_loc3_ != "null")
               {
                  if(_loc3_ != "void")
                  {
                     HeroInfo.cellanCosmetics["hidden_weapon"] = getDefinitionByName(_loc3_);
                  }
               }
            }
            _loc3_ = _loc2_["hidden_shield"];
            if(_loc3_)
            {
               if(_loc3_ != "null")
               {
                  if(_loc3_ != "void")
                  {
                     HeroInfo.cellanCosmetics["hidden_shield"] = getDefinitionByName(_loc3_);
                  }
               }
            }
            _loc3_ = _loc2_["hidden_armorHelmet"];
            if(_loc3_)
            {
               if(_loc3_ != "null")
               {
                  if(_loc3_ != "void")
                  {
                     HeroInfo.cellanCosmetics["hidden_armorHelmet"] = getDefinitionByName(_loc3_);
                  }
               }
            }
            _loc3_ = _loc2_["hidden_armorTorso"];
            if(_loc3_)
            {
               if(_loc3_ != "null")
               {
                  if(_loc3_ != "void")
                  {
                     HeroInfo.cellanCosmetics["hidden_armorTorso"] = getDefinitionByName(_loc3_);
                  }
               }
            }
            _loc3_ = _loc2_["hidden_armorArms"];
            if(_loc3_)
            {
               if(_loc3_ != "null")
               {
                  if(_loc3_ != "void")
                  {
                     HeroInfo.cellanCosmetics["hidden_armorArms"] = getDefinitionByName(_loc3_);
                  }
               }
            }
            _loc3_ = _loc2_["hidden_armorLegs"];
            if(_loc3_)
            {
               if(_loc3_ != "null")
               {
                  if(_loc3_ != "void")
                  {
                     HeroInfo.cellanCosmetics["hidden_armorLegs"] = getDefinitionByName(_loc3_);
                  }
               }
            }
         }
         if(saveData.heroInfo.weapon[0] == "null")
         {
            HeroInfo.weapon = null;
         }
         else
         {
            HeroInfo.weapon = getDefinitionByName(saveData.heroInfo.weapon[0]);
            Game.compareEncrypted(saveData.heroInfo.weapon[0],saveData.heroInfo.weapon[1]);
         }
         if(saveData.heroInfo.armorHelmet[0] == "null")
         {
            HeroInfo.armorHelmet = null;
         }
         else
         {
            HeroInfo.armorHelmet = getDefinitionByName(saveData.heroInfo.armorHelmet[0]);
            Game.compareEncrypted(saveData.heroInfo.armorHelmet[0],saveData.heroInfo.armorHelmet[1]);
         }
         if(saveData.heroInfo.armorTorso[0] == "null")
         {
            HeroInfo.armorTorso = null;
         }
         else
         {
            HeroInfo.armorTorso = getDefinitionByName(saveData.heroInfo.armorTorso[0]);
            Game.compareEncrypted(saveData.heroInfo.armorTorso[0],saveData.heroInfo.armorTorso[1]);
         }
         if(saveData.heroInfo.armorArms[0] == "null")
         {
            HeroInfo.armorArms = null;
         }
         else
         {
            HeroInfo.armorArms = getDefinitionByName(saveData.heroInfo.armorArms[0]);
            Game.compareEncrypted(saveData.heroInfo.armorArms[0],saveData.heroInfo.armorArms[1]);
         }
         if(saveData.heroInfo.armorLegs[0] == "null")
         {
            HeroInfo.armorLegs = null;
         }
         else
         {
            HeroInfo.armorLegs = getDefinitionByName(saveData.heroInfo.armorLegs[0]);
            Game.compareEncrypted(saveData.heroInfo.armorLegs[0],saveData.heroInfo.armorLegs[1]);
         }
         if(saveData.heroInfo.shield[0] == "null")
         {
            HeroInfo.shield = null;
         }
         else
         {
            HeroInfo.shield = getDefinitionByName(saveData.heroInfo.shield[0]);
            Game.compareEncrypted(saveData.heroInfo.shield[0],saveData.heroInfo.shield[1]);
         }
         HeroInfo.accessory = new Array();
         if(saveData.heroInfo.accessory[0] != "null")
         {
            _loc1_ = 0;
            while(_loc1_ < saveData.heroInfo.accessory[0].length)
            {
               HeroInfo.accessory.push(getDefinitionByName(saveData.heroInfo.accessory[0][_loc1_]));
               _loc1_++;
            }
         }
      }
      
      private static function loadQuickSlots() : *
      {
         Game.compareEncrypted(String(saveData.heroInfo.quickSlots[0]),saveData.heroInfo.quickSlots[1]);
         HeroInfo.quickSlots = new Array();
         var _loc1_:uint = 0;
         while(_loc1_ < saveData.heroInfo.quickSlots[0].length)
         {
            if(saveData.heroInfo.quickSlots[0][_loc1_] != null)
            {
               HeroInfo.quickSlots[_loc1_] = new Array();
               HeroInfo.quickSlots[_loc1_][0] = getDefinitionByName(saveData.heroInfo.quickSlots[0][_loc1_][0]);
               HeroInfo.quickSlots[_loc1_][1] = saveData.heroInfo.quickSlots[0][_loc1_][1];
            }
            else
            {
               HeroInfo.quickSlots[_loc1_] = null;
            }
            _loc1_++;
         }
      }
      
      private static function loadSkillsAndAttacks() : *
      {
         var _loc1_:uint = 0;
         Game.compareEncrypted(String(saveData.heroInfo.atksAttacks[0]),saveData.heroInfo.atksAttacks[1]);
         Game.compareEncrypted(String(saveData.heroInfo.atksMagic[0]),saveData.heroInfo.atksMagic[1]);
         HeroInfo.atksAttacks = new Array();
         HeroInfo.atksMagic = new Array();
         HeroInfo.skillQuickSlots = new Array();
         _loc1_ = 0;
         while(_loc1_ < saveData.heroInfo.atksAttacks[0].length)
         {
            HeroInfo.atksAttacks.push(getDefinitionByName(saveData.heroInfo.atksAttacks[0][_loc1_]));
            _loc1_++;
         }
         _loc1_ = 0;
         while(_loc1_ < saveData.heroInfo.atksMagic[0].length)
         {
            HeroInfo.atksMagic.push(getDefinitionByName(saveData.heroInfo.atksMagic[0][_loc1_]));
            _loc1_++;
         }
         Game.compareEncrypted(String(saveData.heroInfo.skillQuickSlots[0]),saveData.heroInfo.skillQuickSlots[1]);
         var _loc2_:uint = 0;
         while(_loc2_ < 8)
         {
            if(saveData.heroInfo.skillQuickSlots[0][_loc2_] != null && saveData.heroInfo.skillQuickSlots[0][_loc2_] != "null")
            {
               HeroInfo.skillQuickSlots.push(getDefinitionByName(saveData.heroInfo.skillQuickSlots[0][_loc2_]));
            }
            else
            {
               HeroInfo.skillQuickSlots.push(null);
            }
            _loc2_++;
         }
      }
      
      private static function loadQuestInfo() : *
      {
         var _loc1_:uint = 0;
         var _loc2_:* = undefined;
         var _loc3_:* = undefined;
         var _loc4_:* = undefined;
         var _loc5_:uint = 0;
         Game.compareEncrypted(String(saveData.heroInfo.curQuests[0]),saveData.heroInfo.curQuests[1]);
         Game.compareEncrypted(String(saveData.heroInfo.completedQuests[0]),saveData.heroInfo.completedQuests[1]);
         HeroInfo.curQuests = new Array();
         HeroInfo.completedQuests = new Array();
         _loc1_ = 0;
         while(_loc1_ < saveData.heroInfo.curQuests[0].length)
         {
            HeroInfo.curQuests[_loc1_] = new Array();
            _loc2_ = saveData.heroInfo.curQuests[0][_loc1_][0];
            _loc3_ = saveData.heroInfo.curQuests[0][_loc1_][1];
            _loc4_ = saveData.heroInfo.curQuests[0][_loc1_][2];
            HeroInfo.curQuests[_loc1_][0] = getDefinitionByName(_loc2_);
            if(_loc3_ is Array)
            {
               HeroInfo.curQuests[_loc1_][1] = new Array();
               _loc5_ = 0;
               while(_loc5_ < _loc3_.length)
               {
                  HeroInfo.curQuests[_loc1_][1].push(_loc3_[_loc5_]);
                  _loc5_++;
               }
            }
            HeroInfo.curQuests[_loc1_][2] = _loc4_;
            _loc1_++;
         }
         _loc1_ = 0;
         while(_loc1_ < saveData.heroInfo.completedQuests[0].length)
         {
            HeroInfo.completedQuests.push(getDefinitionByName(saveData.heroInfo.completedQuests[0][_loc1_]));
            _loc1_++;
         }
      }
      
      private static function loadTeleportAreas() : *
      {
         Game.compareEncrypted(String(saveData.heroInfo.teleportAreas[0]),saveData.heroInfo.teleportAreas[1]);
         HeroInfo.teleportAreas = new Array();
         var _loc1_:uint = 0;
         while(_loc1_ < saveData.heroInfo.teleportAreas[0].length)
         {
            HeroInfo.teleportAreas.push(getDefinitionByName(saveData.heroInfo.teleportAreas[0][_loc1_]));
            _loc1_++;
         }
      }
      
      private static function loadStatuesUnlocked() : *
      {
         Game.compareEncrypted(String(saveData.heroInfo.statuesUnlocked[0]),saveData.heroInfo.statuesUnlocked[1]);
         HeroInfo.statuesUnlocked = new Array();
         var _loc1_:uint = 0;
         while(_loc1_ < saveData.heroInfo.statuesUnlocked[0].length)
         {
            HeroInfo.statuesUnlocked.push(getDefinitionByName(saveData.heroInfo.statuesUnlocked[0][_loc1_]));
            _loc1_++;
         }
      }
      
      private static function loadEggs() : *
      {
         var _loc1_:uint = 0;
         Game.compareEncrypted(String(saveData.invEggs[0]),saveData.invEggs[1]);
         Game.compareEncrypted(String(saveData.eggArr[0]),saveData.eggArr[1]);
         Eggs.invEggs = new Array();
         _loc1_ = 0;
         while(_loc1_ < saveData.invEggs[0].length)
         {
            Eggs.invEggs.push(getDefinitionByName(saveData.invEggs[0][_loc1_]));
            _loc1_++;
         }
         Eggs.eggArr = new Array();
         _loc1_ = 0;
         while(_loc1_ < saveData.eggArr[0].length)
         {
            Eggs.eggArr[_loc1_] = new Array();
            Eggs.eggArr[_loc1_][0] = getDefinitionByName(saveData.eggArr[0][_loc1_][0]);
            Eggs.eggArr[_loc1_][1] = saveData.eggArr[0][_loc1_][1];
            Eggs.eggArr[_loc1_][2] = saveData.eggArr[0][_loc1_][2];
            _loc1_++;
         }
      }
      
      private static function loadBossesKilled() : *
      {
         Game.compareEncrypted(String(saveData.heroInfo.bossesKilled[0]),saveData.heroInfo.bossesKilled[1]);
         HeroInfo.bossesKilled = new Array();
         var _loc1_:uint = 0;
         while(_loc1_ < saveData.heroInfo.bossesKilled[0].length)
         {
            HeroInfo.bossesKilled.push(getDefinitionByName(saveData.heroInfo.bossesKilled[0][_loc1_]));
            _loc1_++;
         }
      }
      
      private static function loadItemsCrafted() : *
      {
         var _loc1_:uint = 0;
         if(saveData.heroInfo.itemsCrafted == null)
         {
            HeroInfo.itemsCrafted = new Array();
         }
         else
         {
            Game.compareEncrypted(String(saveData.heroInfo.itemsCrafted[0]),saveData.heroInfo.itemsCrafted[1]);
            HeroInfo.itemsCrafted = new Array();
            _loc1_ = 0;
            while(_loc1_ < saveData.heroInfo.itemsCrafted[0].length)
            {
               HeroInfo.itemsCrafted.push(getDefinitionByName(saveData.heroInfo.itemsCrafted[0][_loc1_]));
               _loc1_++;
            }
         }
      }
      
      private static function loadGatesUnlocked() : *
      {
         Game.compareEncrypted(String(saveData.heroInfo.gatesUnlocked[0]),saveData.heroInfo.gatesUnlocked[1]);
         HeroInfo.gatesUnlocked = new Array();
         var _loc1_:uint = 0;
         while(_loc1_ < saveData.heroInfo.gatesUnlocked[0].length)
         {
            HeroInfo.gatesUnlocked.push(getDefinitionByName(saveData.heroInfo.gatesUnlocked[0][_loc1_]));
            _loc1_++;
         }
      }
      
      private static function loadTutorialData() : *
      {
         Game.compareEncrypted(saveData.heroInfo.IntroMap1[0],saveData.heroInfo.IntroMap1[1]);
         HeroInfo.IntroMap1 = saveData.heroInfo.IntroMap1[0];
         Game.compareEncrypted(saveData.heroInfo.IntroMap2[0],saveData.heroInfo.IntroMap2[1]);
         HeroInfo.IntroMap2 = saveData.heroInfo.IntroMap2[0];
         Game.compareEncrypted(saveData.heroInfo.IntroMap2Stick[0],saveData.heroInfo.IntroMap2Stick[1]);
         HeroInfo.IntroMap2Stick = saveData.heroInfo.IntroMap2Stick[0];
         Game.compareEncrypted(saveData.heroInfo.IntroMap2Equip[0],saveData.heroInfo.IntroMap2Equip[1]);
         HeroInfo.IntroMap2Equip = saveData.heroInfo.IntroMap2Equip[0];
         Game.compareEncrypted(saveData.heroInfo.IntroMap3[0],saveData.heroInfo.IntroMap3[1]);
         HeroInfo.IntroMap3 = saveData.heroInfo.IntroMap3[0];
         Game.compareEncrypted(saveData.heroInfo.tutEgg[0],saveData.heroInfo.tutEgg[1]);
         HeroInfo.tutEgg = saveData.heroInfo.tutEgg[0];
         Game.compareEncrypted(saveData.heroInfo.tutLevelUp[0],saveData.heroInfo.tutLevelUp[1]);
         HeroInfo.tutLevelUp = saveData.heroInfo.tutLevelUp[0];
         Game.compareEncrypted(saveData.heroInfo.IntroMap4[0],saveData.heroInfo.IntroMap4[1]);
         HeroInfo.IntroMap4 = saveData.heroInfo.IntroMap4[0];
         Game.compareEncrypted(saveData.heroInfo.tutPetDeath[0],saveData.heroInfo.tutPetDeath[1]);
         HeroInfo.tutPetDeath = saveData.heroInfo.tutPetDeath[0];
         Game.compareEncrypted(saveData.heroInfo.IntroMap5[0],saveData.heroInfo.IntroMap5[1]);
         HeroInfo.IntroMap5 = saveData.heroInfo.IntroMap5[0];
         Game.compareEncrypted(saveData.heroInfo.IntroMap5FirstOre[0],saveData.heroInfo.IntroMap5FirstOre[1]);
         HeroInfo.IntroMap5FirstOre = saveData.heroInfo.IntroMap5FirstOre[0];
         Game.compareEncrypted(saveData.heroInfo.IntroMap5SigilSpeech[0],saveData.heroInfo.IntroMap5SigilSpeech[1]);
         HeroInfo.IntroMap5SigilSpeech = saveData.heroInfo.IntroMap5SigilSpeech[0];
         Game.compareEncrypted(saveData.heroInfo.IntroMap5SigilQuests[0],saveData.heroInfo.IntroMap5SigilQuests[1]);
         HeroInfo.IntroMap5SigilQuests = saveData.heroInfo.IntroMap5SigilQuests[0];
         Game.compareEncrypted(saveData.heroInfo.IntroMap5SigilBossQuest[0],saveData.heroInfo.IntroMap5SigilBossQuest[1]);
         HeroInfo.IntroMap5SigilBossQuest = saveData.heroInfo.IntroMap5SigilBossQuest[0];
         Game.compareEncrypted(saveData.heroInfo.IntroStable[0],saveData.heroInfo.IntroStable[1]);
         HeroInfo.IntroStable = saveData.heroInfo.IntroStable[0];
         Game.compareEncrypted(saveData.heroInfo.IntroPetRes[0],saveData.heroInfo.IntroPetRes[1]);
         HeroInfo.IntroPetRes = saveData.heroInfo.IntroPetRes[0];
         Game.compareEncrypted(saveData.heroInfo.IntroTeleport[0],saveData.heroInfo.IntroTeleport[1]);
         HeroInfo.IntroTeleport = saveData.heroInfo.IntroTeleport[0];
         if(saveData.heroInfo.IntroTalisman == null)
         {
            HeroInfo.IntroTalisman = false;
         }
         else
         {
            Game.compareEncrypted(saveData.heroInfo.IntroTalisman[0],saveData.heroInfo.IntroTalisman[1]);
            HeroInfo.IntroTalisman = saveData.heroInfo.IntroTalisman[0];
         }
         Game.compareEncrypted(saveData.heroInfo.IntroMeanie[0],saveData.heroInfo.IntroMeanie[1]);
         HeroInfo.IntroMeanie = saveData.heroInfo.IntroMeanie[0];
         Game.compareEncrypted(saveData.heroInfo.IntroTown[0],saveData.heroInfo.IntroTown[1]);
         HeroInfo.IntroTown = saveData.heroInfo.IntroTown[0];
         Game.compareEncrypted(saveData.heroInfo.IntroArea2Map5[0],saveData.heroInfo.IntroArea2Map5[1]);
         HeroInfo.IntroArea2Map5 = saveData.heroInfo.IntroArea2Map5[0];
         Game.compareEncrypted(saveData.heroInfo.endGameSpeech[0],saveData.heroInfo.endGameSpeech[1]);
         HeroInfo.endGameSpeech = saveData.heroInfo.endGameSpeech[0];
         if(saveData.heroInfo.hasBloodOfCrius == null)
         {
            HeroInfo.hasBloodOfCrius = false;
         }
         else
         {
            Game.compareEncrypted(saveData.heroInfo.hasBloodOfCrius[0],saveData.heroInfo.hasBloodOfCrius[1]);
            HeroInfo.hasBloodOfCrius = saveData.heroInfo.hasBloodOfCrius[0];
         }
         if(saveData.heroInfo.hasBloodOfOceanus == null)
         {
            HeroInfo.hasBloodOfOceanus = false;
         }
         else
         {
            Game.compareEncrypted(saveData.heroInfo.hasBloodOfOceanus[0],saveData.heroInfo.hasBloodOfOceanus[1]);
            HeroInfo.hasBloodOfOceanus = saveData.heroInfo.hasBloodOfOceanus[0];
         }
         if(saveData.heroInfo.hasBloodOfCronus == null)
         {
            HeroInfo.hasBloodOfCronus = false;
         }
         else
         {
            Game.compareEncrypted(saveData.heroInfo.hasBloodOfCronus[0],saveData.heroInfo.hasBloodOfCronus[1]);
            HeroInfo.hasBloodOfCronus = saveData.heroInfo.hasBloodOfCronus[0];
         }
         if(saveData.heroInfo.hasBloodOfIapetus == null)
         {
            HeroInfo.hasBloodOfIapetus = false;
         }
         else
         {
            Game.compareEncrypted(saveData.heroInfo.hasBloodOfIapetus[0],saveData.heroInfo.hasBloodOfIapetus[1]);
            HeroInfo.hasBloodOfIapetus = saveData.heroInfo.hasBloodOfIapetus[0];
         }
         if(saveData.heroInfo.hasBloodOfGaea == null)
         {
            HeroInfo.hasBloodOfGaea = false;
         }
         else
         {
            Game.compareEncrypted(saveData.heroInfo.hasBloodOfGaea[0],saveData.heroInfo.hasBloodOfGaea[1]);
            HeroInfo.hasBloodOfGaea = saveData.heroInfo.hasBloodOfGaea[0];
         }
         if(saveData.heroInfo.hasBloodOfCoeus == null)
         {
            HeroInfo.hasBloodOfCoeus = false;
         }
         else
         {
            Game.compareEncrypted(saveData.heroInfo.hasBloodOfCoeus[0],saveData.heroInfo.hasBloodOfCoeus[1]);
            HeroInfo.hasBloodOfCoeus = saveData.heroInfo.hasBloodOfCoeus[0];
         }
         if(saveData.heroInfo.hasBloodOfHyperion == null)
         {
            HeroInfo.hasBloodOfHyperion = false;
         }
         else
         {
            Game.compareEncrypted(saveData.heroInfo.hasBloodOfHyperion[0],saveData.heroInfo.hasBloodOfHyperion[1]);
            HeroInfo.hasBloodOfHyperion = saveData.heroInfo.hasBloodOfHyperion[0];
         }
      }
      
      private static function loadMapItems() : *
      {
         Game.compareEncrypted(String(saveData.heroInfo.mapItems[0]),saveData.heroInfo.mapItems[1]);
         HeroInfo.mapItems = new Array();
         var _loc1_:uint = 0;
         while(_loc1_ < saveData.heroInfo.mapItems[0].length)
         {
            HeroInfo.mapItems.push(getDefinitionByName(saveData.heroInfo.mapItems[0][_loc1_]));
            _loc1_++;
         }
      }
      
      private static function addCloseButton() : *
      {
         var _loc1_:* = new intGameMedBtn();
         MC.addChild(_loc1_);
         _loc1_.btnName.text = "Cancel";
         _loc1_.x = 38;
         _loc1_.y = MC.height - 75;
         _loc1_.mouseChildren = false;
         _loc1_.addEventListener(MouseEvent.ROLL_OVER,Global.btnRollOver,false,0,true);
         _loc1_.addEventListener(MouseEvent.ROLL_OUT,Global.btnRollOut,false,0,true);
         _loc1_.addEventListener(MouseEvent.MOUSE_UP,closeInterface,false,0,true);
         _loc1_.addEventListener(MouseEvent.MOUSE_UP,Global.buttonClickSound,false,0,true);
      }
      
      private static function loadRefs() : *
      {
      }
   }
}

