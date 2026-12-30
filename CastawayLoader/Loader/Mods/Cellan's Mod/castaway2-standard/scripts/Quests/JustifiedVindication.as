package Quests
{
   import Weapons.Clubs.Vindicator;
   
   public class JustifiedVindication
   {
      
      public static var preReqQuest:Array;
      
      public static var questEnemy:Array;
      
      public static var questItem:Array;
      
      public static var questName:String = "Justice Served";
      
      public static var questDesc:String = "Craft a Paladin Mace by combining 1 Guard\'s Mace and 1 Iron Globe.";
      
      public static var preReqLvl:uint = 1;
      
      public static var questType:uint = 2;
      
      public static var questCraft:Array = [[Vindicator,1]];
      
      public static var questRewards:Array = [];
      
      public static var questEXP:uint = 325;
      
      public function JustifiedVindication()
      {
         super();
      }
      
      public static function questProgress(param1:Number) : void
      {
      }
      
      public static function questComplete() : void
      {
      }
   }
}

