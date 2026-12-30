package Quests
{
   import Enemies.BlueBeetle_Baby;
   
   public class TheBabyBlues
   {
      
      public static var preReqLvl:uint;
      
      public static var questItem:Array;
      
      public static var questCraft:Array;
      
      public static var questName:String = "The Baby Blues";
      
      public static var questDesc:String = "Eliminate 25 baby blue beetles.";
      
      public static var preReqQuest:Array = [ItHasBegun];
      
      public static var questType:uint = 0;
      
      public static var questEnemy:Array = [[BlueBeetle_Baby,25]];
      
      public static var questRewards:Array = [];
      
      public static var questEXP:uint = 0;
      
      public static var questGold:uint = 80;
      
      public function TheBabyBlues()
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

