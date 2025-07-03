@isTest
public class RDStationCallbackControllerTest {
    @isTest
    static void testRDStationCallbackController() {

        PageReference pageRef = Page.RDStationCallback;
        Test.setCurrentPage(pageRef);

        ApexPages.currentPage().getParameters().put('code', '123ABC');
        ApexPages.currentPage().getParameters().put('state', 'xyzState');

        RDStationCallbackController controller = new RDStationCallbackController();
        
        System.assertEquals('123ABC', controller.code);
        System.assertEquals('xyzState', controller.state);
    }
}