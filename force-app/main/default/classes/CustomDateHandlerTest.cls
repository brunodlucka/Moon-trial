@isTest
public class CustomDateHandlerTest {
    
    public static void setCurrentDate(Date newDate) {

        CustomDateTest customDateTest = new CustomDateTest();

        customDateTest.applyTodayTeste(newDate);

    }

    private class CustomDateTest extends CustomDate {

        public void applyTodayTeste(Date newDate) {
            CustomDate.GetCurrent().setCurrent(newDate);
        }
    }
}