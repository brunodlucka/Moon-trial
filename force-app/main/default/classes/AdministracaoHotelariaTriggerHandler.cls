public class AdministracaoHotelariaTriggerHandler {
    public void onAfterInsert (List<Administracao_Hotelaria__c> novaListaDeAdministracaoHotelaria) {
        CriarSinonimoPadraoUseCase criarSinonimoPadraoUseCase = new CriarSinonimoPadraoUseCase(
            new SinonimoRepository(),
            new AdministracaoHotelariaRepository()
        );

        criarSinonimoPadraoUseCase.executar(novaListaDeAdministracaoHotelaria);
    }
}