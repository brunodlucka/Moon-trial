Log log = new Log();
List<Resgate__c> resgates = new ResgateRepository().obterResgateDeReservasMontrealPorNumeroDaReserva(obterNumerosDaReserva());

try {
    new GerarPedidoReservaSAPUseCase(resgates).executar();
} catch (Exception ex) {
    log.excecaoSemSalvar(ex);
    log.setResgateId(resgates[0].Id);
    log.setContaId(resgates[0].Conta__c);
    log.salvar();
}

// método que seleciona os números de reserva que serão processados
public static Set<String> obterNumerosDaReserva() {
    return new Set<String> {
        'RES049762-4529'
    };
}