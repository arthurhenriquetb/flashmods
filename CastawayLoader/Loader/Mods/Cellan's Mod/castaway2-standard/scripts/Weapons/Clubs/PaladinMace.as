package Weapons.Clubs
{
   public class PaladinMace
   {
      
      public static var itemName:String = "Demigod Mace";
      
      public static var itemDesc:String = "Perfect for bringing down Holy Smite.";
      
      public static var itemWeight:uint = 9;
      
      public static var itemValue:uint = 700;
      
      public static var itemCategory:uint = 0;
      
      public static var itemIco:Class = itemIcoClubPaladinMace;
      
      public static var MC:Class = weaponClubPaladinMace;
      
      public static var stackable:Boolean = true;
      
      public static var equipmentType:String = "weapon";
      
      public static var statSTR:uint = 25;
      
      public static var statDEF:uint = 0;
      
      public static var statAGI:uint = 0;
      
      public static var statMAG:uint = 5;
      
      public static var classification:String = "Club";
      
      public static var delayTime:Number = 2.5;
      
      public static var recoilAmt:uint = 22;
      
      public static var critPercentage:uint = 5;
      
      public static var stunPercentage:uint = 12;
      
      public static var stunTime:uint = 5;
      
      public function PaladinMace()
      {
         super();
      }
      
      public static function init(param1:Object, param2:Object) : *
      {
      }
   }
}

