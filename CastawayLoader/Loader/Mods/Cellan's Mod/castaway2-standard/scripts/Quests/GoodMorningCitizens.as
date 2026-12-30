package Quests
{
   import Weapons.Clubs.MorningStar;
   
   public class GoodMorningCitizens
   {
      
      public static var preReqQuest:Array;
      
      public static var questEnemy:Array;
      
      public static var questItem:Array;
      
      public static var questName:String = "A Club Fit for a God";
      
      public static var questDesc:String = "Create a Beetle God Club in the mighty fires of Rhea\'s Forge.";
      
      public static var preReqLvl:uint = 1;
      
      public static var questType:uint = 2;
      
      public static var questCraft:Array = [[MorningStar,1]];
      
      public static var questCraftForge:Boolean = true;
      
      public static var questRewards:Array = [];
      
      public static var questEXP:uint = 600;
      
      public function GoodMorningCitizens()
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

