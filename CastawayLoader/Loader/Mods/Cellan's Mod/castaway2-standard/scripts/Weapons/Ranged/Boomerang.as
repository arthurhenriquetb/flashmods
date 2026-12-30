package Weapons.Ranged
{
   import Projectiles.Boomerang;
   
   public class Boomerang
   {
      
      public static var itemName:String = "Boomerang";
      
      public static var itemDesc:String = "A classic Boomerang that has a chance of stunning its target.";
      
      public static var itemWeight:uint = 0;
      
      public static var itemCategory:uint = 0;
      
      public static var itemValue:uint = 0;
      
      public static var itemIco:Class = itemIcoBoomerang;
      
      public static var MC:Class = weaponRangedBoomerang;
      
      public static var isPremium:Boolean = true;
      
      public static var equipmentType:String = "weapon";
      
      public static var statSTR:uint = 10;
      
      public static var statDEF:uint = 0;
      
      public static var statAGI:uint = 0;
      
      public static var statMAG:uint = 0;
      
      public static var ranged:Boolean = true;
      
      public static var projectile:Object = Projectiles.Boomerang;
      
      public static var classification:String = "Ranged";
      
      public static var delayTime:Number = 0.2;
      
      public static var recoilAmt:uint = 12;
      
      public static var critPercentage:uint = 40;
      
      public static var stunPercentage:uint = 20;
      
      public static var stunTime:uint = 5;
      
      public function Boomerang()
      {
         super();
      }
      
      public static function init(param1:Object, param2:Object) : *
      {
      }
   }
}

