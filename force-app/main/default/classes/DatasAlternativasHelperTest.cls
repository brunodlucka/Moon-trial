@isTest
public class DatasAlternativasHelperTest {
    @TestSetup
    static void makeData(){

        Empresa__c limiteCheckIn = new Empresa__c();
        limiteCheckIn.Name = 'LimiteCheckInAlternativo';
        limiteCheckIn.Valor__c = '1';
        insert limiteCheckIn;

        Empresa__c limiteCheckOut = new Empresa__c();
        limiteCheckOut.Name = 'LimiteCheckOutAlternativo';
        limiteCheckOut.Valor__c = '1';
        insert limiteCheckOut;

    }

    @isTest 
    public static void obterDatasAlternativasTeste(){

        Date checkIn = Date.today().addDays(5);
        Date checkOut = Date.today().addDays(6);

        Test.startTest();
            DatasAlternativasHelper.DatasAlternativasDTO DTO = DatasAlternativasHelper.obterDatasAlternativas(checkIn, checkOut);
        Test.stopTest();

        Assert.isNotNull(DTO.dataCheckinAlternativoUm);
        Assert.isNotNull(DTO.dataCheckinAlternativoDois);
        Assert.isNotNull(DTO.dataCheckOutAlternativoUm);
        Assert.isNotNull(DTO.dataCheckOutAlternativoDois);

    }
}