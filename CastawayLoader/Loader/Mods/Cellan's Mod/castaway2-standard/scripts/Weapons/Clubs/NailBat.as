package Weapons.Clubs
{
   public class NailBat
   {
      
      public static var itemName:String = "Guard\'s Mace";
      
      public static var itemDesc:String = "Slow, but brings about quick and blunt justice.";
      
      public static var itemWeight:uint = 8;
      
      public static var itemValue:uint = 200;
      
      public static var itemCategory:uint = 0;
      
      public static var itemIco:Class = itemIcoClubNailBat;
      
      public static var MC:Class = weaponClubNailBat;
      
      public static var stackable:Boolean = true;
      
      public static var equipmentType:String = "weapon";
      
      public static var statSTR:uint = 16;
      
      public static var statDEF:uint = 0;
      
      public static var statAGI:uint = 0;
      
      public static var statMAG:uint = 0;
      
      public static var classification:String = "Club";
      
      public static var delayTime:Number = 2.2;
      
      public static var recoilAmt:uint = 20;
      
      public static var critPercentage:uint = 7;
      
      public static var stunPercentage:uint = 12;
      
      public static var stunTime:uint = 5;
      
      public function NailBat()
      {
         super();
      }
      
      public static function init(param1:Object, param2:Object) : *
      {
      }
   }
}

