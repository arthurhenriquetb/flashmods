package Quests
{
   import Weapons.Clubs.PaladinMace;
   
   public class HolySmite
   {
      
      public static var preReqQuest:Array;
      
      public static var questEnemy:Array;
      
      public static var questItem:Array;
      
      public static var questName:String = "Holy Smite";
      
      public static var questDesc:String = "Create a Demigod Mace in the mighty fires of the Forge of Tethys.";
      
      public static var preReqLvl:uint = 1;
      
      public static var questType:uint = 2;
      
      public static var questCraft:Array = [[PaladinMace,1]];
      
      public static var questCraftForge:Boolean = true;
      
      public static var questRewards:Array = [];
      
      public static var questEXP:uint = 400;
      
      public function HolySmite()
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

