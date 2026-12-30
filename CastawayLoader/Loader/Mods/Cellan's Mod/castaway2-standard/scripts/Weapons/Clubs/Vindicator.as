package Weapons.Clubs
{
   public class Vindicator
   {
      
      public static var itemName:String = "Paladin Mace";
      
      public static var itemDesc:String = "A sacred mace, delivers justice with a heavy hand.";
      
      public static var itemWeight:uint = 10;
      
      public static var itemValue:uint = 500;
      
      public static var itemCategory:uint = 0;
      
      public static var itemIco:Class = itemIcoClubVindicator;
      
      public static var MC:Class = weaponClubVindicator;
      
      public static var stackable:Boolean = true;
      
      public static var equipmentType:String = "weapon";
      
      public static var statSTR:uint = 22;
      
      public static var statDEF:uint = 0;
      
      public static var statAGI:uint = 0;
      
      public static var statMAG:uint = 0;
      
      public static var classification:String = "Club";
      
      public static var delayTime:Number = 2.7;
      
      public static var recoilAmt:uint = 22;
      
      public static var critPercentage:uint = 10;
      
      public static var stunPercentage:uint = 25;
      
      public static var stunTime:uint = 7;
      
      public function Vindicator()
      {
         super();
      }
      
      public static function init(param1:Object, param2:Object) : *
      {
      }
   }
}

