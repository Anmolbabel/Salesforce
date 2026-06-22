@isTest
public class TemperatureTest {
	@isTest
    public static void tempTest(){
        Decimal res = Temperature.FtoC(5);
        System.assertEquals(15,res);
    }
}