public class RDStationCallbackController {
    public String code { get; set; }
    public String state { get; set; }

    public RDStationCallbackController() {
        code = ApexPages.currentPage().getParameters().get('code');
        state = ApexPages.currentPage().getParameters().get('state');
    }
}