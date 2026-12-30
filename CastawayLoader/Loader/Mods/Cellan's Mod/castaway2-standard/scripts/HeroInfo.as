package
{
   import Accessories.*;
   import Armor.Arms.*;
   import Armor.Helmets.*;
   import Armor.Legs.*;
   import Armor.Torsos.*;
   import Attacks.*;
   import Enemies.*;
   import Items.*;
   import Maps.Area1.*;
   import Maps.Area2.*;
   import Maps.Area3.*;
   import Maps.Area4.*;
   import Maps.Area5.*;
   import Maps.Area6.*;
   import Maps.Area7.*;
   import Maps.Area8.*;
   import Materials.*;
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
   
   public class HeroInfo
   {
      
      public static var Obj:Object;
      
      public static var poisonTimer:TweenMax;
      
      public static var poisonDamageAmt:uint;
      
      public static var cellanCosmetics:Object;
      
      public static var charName:String = "LikwidGames";
      
      public static var lvl:uint = 5;
      
      public static var ngPlusLevel:uint = 0;
      
      public static var gameCompleted:Boolean = false;
      
      public static var HP:int = 60;
      
      public static var MP:int = 200;
      
      public static var EXP:uint = 0;
      
      public static var STR:uint = 12;
      
      public static var weapSTR:uint = 0;
      
      public static var DEF:uint = 10;
      
      public static var AGI:uint = 7;
      
      public static var MAG:uint = 5;
      
      public static var upgradePoints:uint = 0;
      
      public static var skillPoints:uint = 20;
      
      public static var gold:Number = 22220;
      
      public static var inventoryLimit:uint = 28;
      
      public static var inventoryEquipment:Array = new Array([Stick,1],[Shank,1],[Beetle,1],[Armor.Helmets.Golem,1],[Armor.Torsos.Golem,1],[Armor.Arms.Golem,1],[Armor.Legs.Golem,1]);
      
      public static var inventoryItems:Array = new Array([BloodOfOceanus,1],[GateKey,1],[CastawayFeather,1],[HealthPotion_sm,1],[HealingHerb,20]);
      
      public static var inventoryMaterials:Array = new Array([IronOre,1],[Hide,6],[Shell,5],[EmptyBottle,2],[Alkahest,2]);
      
      public static var inventoryPremium:Array = new Array();
      
      public static var petBloodNum:uint = 0;
      
      public static var quickSlots:Array = new Array(null,null,null,null,null);
      
      public static var weapon:Object = Shank;
      
      public static var armorHelmet:Object = null;
      
      public static var armorTorso:Object = null;
      
      public static var armorArms:Object = null;
      
      public static var armorLegs:Object = null;
      
      public static var shield:Object = Beetle;
      
      public static var accessory:Array = new Array();
      
      public static var atksAttacks:Array = new Array(ShieldBash,Spin);
      
      public static var atksMagic:Array = new Array(Fireball,FireWall,FireSprite,Lightning,LightningTrap,ThunderDome);
      
      public static var skillQuickSlots:Array = new Array(FireWall,IceWall,Boost,Fireball,Heal,Lightning,Spin,ShieldBash);
      
      public static var curQuests:Array = new Array([MakeItSharp,[1],true],[SoftensTheBlows,[1],true],[SoftensTheBlows,[1],true],[SoftensTheBlows,[1],true],[SoftensTheBlows,[1],true],[SoftensTheBlows,[1],true],[SoftensTheBlows,[1],true],[SoftensTheBlows,[1],true],[SoftensTheBlows,[1],true],[SoftensTheBlows,[1],true]);
      
      public static var completedQuests:Array = new Array(BewareofthatBlindSpot);
      
      public static var teleportAreas:Array = new Array(Maps.Area2.Map5,Maps.Area4.Map3);
      
      public static var statuesUnlocked:Array = new Array();
      
      public static var mapItems:Array = new Array();
      
      public static var gatesUnlocked:Array = new Array();
      
      public static var bossesKilled:Array = new Array();
      
      public static var itemsCrafted:Array = new Array();
      
      public static var IntroMap1:Boolean = true;
      
      public static var IntroMap2:Boolean = true;
      
      public static var IntroMap2Stick:Boolean = true;
      
      public static var IntroMap2Equip:Boolean = true;
      
      public static var IntroMap3:Boolean = true;
      
      public static var tutEgg:Boolean = true;
      
      public static var tutLevelUp:Boolean = true;
      
      public static var IntroMap4:Boolean = true;
      
      public static var tutPetDeath:Boolean = true;
      
      public static var IntroMap5:Boolean = true;
      
      public static var IntroMap5FirstOre:Boolean = true;
      
      public static var IntroMap5SigilSpeech:Boolean = true;
      
      public static var IntroMap5SigilQuests:Boolean = true;
      
      public static var IntroMap5SigilBossQuest:Boolean = true;
      
      public static var IntroStable:Boolean = true;
      
      public static var IntroPetRes:Boolean = true;
      
      public static var IntroTeleport:Boolean = true;
      
      public static var IntroMeanie:Boolean = true;
      
      public static var hasBloodOfCrius:Boolean = false;
      
      public static var hasBloodOfOceanus:Boolean = false;
      
      public static var hasBloodOfCronus:Boolean = false;
      
      public static var hasBloodOfIapetus:Boolean = false;
      
      public static var hasBloodOfGaea:Boolean = false;
      
      public static var hasBloodOfCoeus:Boolean = false;
      
      public static var hasBloodOfHyperion:Boolean = false;
      
      public static var IntroTown:Boolean = true;
      
      public static var IntroArea2Map5:Boolean = true;
      
      public static var IntroTalisman:Boolean = false;
      
      public static var endGameSpeech:Boolean = true;
      
      public static var hasPremiumItems:Boolean = false;
      
      public function HeroInfo()
      {
         super();
      }
      
      public static function addPremiumContent() : *
      {
         if(!HeroInfo.hasPremiumItems)
         {
            HeroInfo.inventoryEquipment.push([RingOfMight,1]);
            HeroInfo.inventoryEquipment.push([FortuneMedallion,1]);
            HeroInfo.inventoryEquipment.push([SprintBoots,1]);
            HeroInfo.inventoryEquipment.push([ArcanePin,1]);
            HeroInfo.inventoryEquipment.push([IceShoes,1]);
            HeroInfo.inventoryEquipment.push([Boomerang,1]);
            HeroInfo.inventoryItems.push([Egg,1,SkullPixie]);
            Eggs.invEggs.push(SkullPixie);
            HeroInfo.gold = HeroInfo.gold + 2000;
            hasPremiumItems = true;
         }
      }
      
      public static function removePremiumContent() : *
      {
         HeroInfo.inventoryPremium = new Array();
         var _loc4_:* = undefined;
         var _loc2_:* = HeroInfo.inventoryEquipment;
         var _loc3_:int = _loc2_.length - 1;
         for(; _loc3_ >= 0; _loc3_--)
         {
            _loc4_ = _loc2_[_loc3_];
            if(_loc4_)
            {
               if(_loc4_[0] !== RingOfMight)
               {
                  if(_loc4_[0] !== FortuneMedallion)
                  {
                     if(_loc4_[0] !== SprintBoots)
                     {
                        if(_loc4_[0] !== ArcanePin)
                        {
                           if(_loc4_[0] !== IceShoes)
                           {
                              if(_loc4_[0] !== Boomerang)
                              {
                                 continue;
                              }
                           }
                        }
                     }
                  }
               }
               _loc2_.splice(_loc3_,1);
            }
         }
         _loc2_ = HeroInfo.inventoryItems;
         _loc3_ = _loc2_.length - 1;
         while(_loc3_ >= 0)
         {
            _loc4_ = _loc2_[_loc3_];
            if(_loc4_)
            {
               if(_loc4_[0] === Egg)
               {
                  if(_loc4_[2] === SkullPixie)
                  {
                     _loc2_.splice(_loc3_,1);
                  }
               }
            }
            _loc3_--;
         }
         var _loc1_:uint = 0;
         while(_loc1_ < Eggs.invEggs.length)
         {
            if(Eggs.invEggs[_loc1_] == SkullPixie)
            {
               Eggs.invEggs.splice(_loc1_,1);
               break;
            }
            _loc1_++;
         }
         HeroInfo.gold = HeroInfo.gold - 2000;
      }
   }
}

