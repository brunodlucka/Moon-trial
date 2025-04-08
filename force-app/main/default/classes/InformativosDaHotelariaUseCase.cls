public without sharing class InformativosDaHotelariaUseCase {

    @AuraEnabled(cacheable=true)
    public static List<String> obterInformativosParaExibir(String hotelCode) {

        List<ItensHotelaria__c> informativos = obterInformativos(hotelCode);

        return filtrarInformativos(informativos);
        
    }

    private static List<ItensHotelaria__c> obterInformativos(String hotelCode) {

        return [
            SELECT 
                Id, 
                Informativo__c,
                Data_de_inicio_do_informativo__c,
                Data_de_termino_do_informativo__c
            FROM
                ItensHotelaria__c
            WHERE 
                Hotel__r.Id_do_hotel_Omnibees__c =: hotelCode
        ];
    }

    private static List<String> filtrarInformativos(List<ItensHotelaria__c> informativos) {

        List<String> informativosParaExibir = new List<String>();

        for (ItensHotelaria__c informativo : informativos) {
            if (estaDentroDoEscopoDeDatas(informativo)) {
                informativosParaExibir.add(informativo.Informativo__c);
            }
        }

        return informativosParaExibir;
    }

    private static Boolean estaDentroDoEscopoDeDatas(ItensHotelaria__c informativo) {
        return informativo.Data_de_inicio_do_informativo__c <= System.today() &&
               informativo.Data_de_termino_do_informativo__c >= System.today();
    }
}