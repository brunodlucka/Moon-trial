try {
    List<Resgate__c> resgates = new ResgateRepository().obterResgateDeReservasMontrealPorNumeroDaReserva(obterNumerosDaReserva());
    new GerarPedidoCompraReservaSAPUseCase(resgates).executar();
} catch (Exception ex) {
    new Log().excecao(ex);
}

// método que seleciona os números de reserva que serão processados
public static Set<String> obterNumerosDaReserva() {
    return new Set<String> {
        'RES040991-1749'
    };
}