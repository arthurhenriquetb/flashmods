package Weapons.Clubs
{
   public class PeaceBaton
   {
      
      public static var itemName:String = "Warpick";
      
      public static var itemDesc:String = "A pick made for war. Crude but effective.";
      
      public static var itemWeight:uint = 8;
      
      public static var itemValue:uint = 250;
      
      public static var itemCategory:uint = 0;
      
      public static var itemIco:Class = itemIcoClubPeaceBaton;
      
      public static var MC:Class = weaponClubPeaceBaton;
      
      public static var stackable:Boolean = true;
      
      public static var equipmentType:String = "weapon";
      
      public static var statSTR:uint = 13;
      
      public static var statDEF:uint = 0;
      
      public static var statAGI:uint = 0;
      
      public static var statMAG:uint = 0;
      
      public static var classification:String = "Club";
      
      public static var delayTime:Number = 2.2;
      
      public static var recoilAmt:uint = 20;
      
      public static var critPercentage:uint = 7;
      
      public static var stunPercentage:uint = 20;
      
      public static var stunTime:uint = 7;
      
      public function PeaceBaton()
      {
         super();
      }
      
      public static function init(param1:Object, param2:Object) : *
      {
      }
   }
}

