public class AdministracaoHotelariaTriggerHandler {
    public void onAfterInsert (List<Administracao_Hotelaria__c> novaListaDeAdministracaoHotelaria) {
        CriarSinonimoPadraoUseCase criarSinonimoPadraoUseCase = new CriarSinonimoPadraoUseCase(
            new SinonimoRepository(),
            new AdministracaoHotelariaRepository()
        );

        criarSinonimoPadraoUseCase.executar(novaListaDeAdministracaoHotelaria);
    }
    public void onBeforeUpdate (List<Administracao_Hotelaria__c> listaAtual, Map<Id,Administracao_Hotelaria__c> mapAnterior) {

        for (Administracao_Hotelaria__c hotel : listaAtual) {
            if (naoDeveAtualizarLocalizao(hotel, mapAnterior)) {
                hotel.Localizacao__c = mapAnterior.get(hotel.Id).Localizacao__c;
            }
            if(mapAnterior.get(hotel.Id).CEPNormalizado__c != hotel.CEPNormalizado__c){
                hotel.BairroNaoEncontradoViaCEP__c = false;
            }
            if(naoDeveAtualizarNome(hotel, mapAnterior)){
                hotel.Hotel_Omnibees__c = mapAnterior.get(hotel.Id).Hotel_Omnibees__c;
            }
        }
    }
    private Boolean naoDeveAtualizarLocalizao(Administracao_Hotelaria__c hotel, Map<Id,Administracao_Hotelaria__c> mapAnterior){
        return (hotel.Id_do_hotel_Omnibees__c != null 
                && mapAnterior.get(hotel.Id).Localizacao__c != hotel.Localizacao__c 
                && !mapAnterior.get(hotel.Id).AtualizarBairro__c
                && hotel.CEPNormalizado__c != null
                && (hotel.CEPNormalizado__c).length() == 8);
    }
    private Boolean naoDeveAtualizarNome(Administracao_Hotelaria__c hotel, Map<Id,Administracao_Hotelaria__c> mapAnterior){
        return (   hotel.Id_do_hotel_Omnibees__c != null 
                && hotel.PreservarNomeEditado__c
                && mapAnterior.get(hotel.Id).Hotel_Omnibees__c != hotel.Hotel_Omnibees__c);
    }
}