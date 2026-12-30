package Weapons.Clubs
{
   public class MorningStar
   {
      
      public static var itemName:String = "Beetle God Club";
      
      public static var itemDesc:String = "Bring your enemies to their knees.";
      
      public static var itemWeight:uint = 12;
      
      public static var itemValue:uint = 1000;
      
      public static var itemCategory:uint = 0;
      
      public static var itemIco:Class = itemIcoClubMorningStar;
      
      public static var MC:Class = weaponClubMorningStar;
      
      public static var stackable:Boolean = true;
      
      public static var equipmentType:String = "weapon";
      
      public static var statSTR:uint = 28;
      
      public static var statDEF:uint = 0;
      
      public static var statAGI:uint = 0;
      
      public static var statMAG:uint = 3;
      
      public static var classification:String = "Club";
      
      public static var delayTime:Number = 3;
      
      public static var recoilAmt:uint = 24;
      
      public static var critPercentage:uint = 10;
      
      public static var stunPercentage:uint = 15;
      
      public static var stunTime:uint = 5;
      
      public function MorningStar()
      {
         super();
      }
      
      public static function init(param1:Object, param2:Object) : *
      {
      }
   }
}

