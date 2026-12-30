package Quests
{
   import Weapons.Clubs.NailBat;
   
   public class GoingOutSwinging
   {
      
      public static var preReqQuest:Array;
      
      public static var questEnemy:Array;
      
      public static var questItem:Array;
      
      public static var questName:String = "Going Out Swinging";
      
      public static var questDesc:String = "Craft a Guard\'s Mace from combining 1 Iron Ingot and 1 Timber.";
      
      public static var preReqLvl:uint = 1;
      
      public static var questType:uint = 2;
      
      public static var questCraft:Array = [[NailBat,1]];
      
      public static var questRewards:Array = [];
      
      public static var questEXP:uint = 150;
      
      public function GoingOutSwinging()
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

