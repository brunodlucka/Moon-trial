List<Resgate__c> resgates = new ResgateRepository().obterPorNomeDoResgate(obterNomesDoResgate());
new GerarPedidosConversaoSAP(resgates).executar();

// método que seleciona os nomes dos resgates que serão processados
public static Set<String> obterNomesDoResgate() {
    return new Set<String> {
        'RGT-00000'
    };
}