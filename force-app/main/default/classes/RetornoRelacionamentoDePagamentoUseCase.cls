public class RetornoRelacionamentoDePagamentoUseCase {

    public List<SBQQ__QuoteLine__c> linhas;
    public List<Item_de_manutencao__c> itens;

    public RetornoRelacionamentoDePagamentoUseCase(List<SBQQ__QuoteLine__c> linhas, List<Item_de_manutencao__c> itens) {
        this.linhas = linhas;
        this.itens = itens;
    }

    public String construirResultado(){

        try {

            Resultado resultado = new Resultado();
            resultado.idSap     = linhas[0].SBQQ__Quote__r.SBQQ__Account__r.Id_SAP_txt__c ?? linhas[0].SBQQ__Quote__r.SBQQ__Account__r.Id_SAP__c;
            resultado.idVindi   = linhas[0].SBQQ__Quote__r.SBQQ__Account__r.Id_Vindi__c;
            resultado.documento = linhas[0].SBQQ__Quote__r.SBQQ__Account__r.Tipo_do_Documento__c;

            resultado.linhasCotacao   = new List<LinhaCotacao>();
            resultado.itensManutencao = new List<ItemManutencao>();

            for (SBQQ__QuoteLine__c linha : linhas) {

                LinhaCotacao linhaCotacao = new LinhaCotacao();
                linhaCotacao.idVindi      = linha.IdVindiItemAssinatura__c;
                linhaCotacao.docEntryBaixa = linha.DocEntry__c;
                linhaCotacao.assinatura    = linha.SBQQ__Subscriptions__r[0]?.Name;

                resultado.linhasCotacao.add(linhaCotacao);
            }

            for (Item_de_manutencao__c item : itens) {

                ItemManutencao itemManutencao = new ItemManutencao();
                itemManutencao.idVindi        = item.IdVindi__c;
                itemManutencao.docEntryBaixa  = item.DocEntry__c;
                itemManutencao.assinatura     = item.Assinatura__r.Name;
                itemManutencao.idFatura       = item.IdFaturaVindi__c;
                itemManutencao.valorLiquido   = item.Valor__c;

                resultado.itensManutencao.add(itemManutencao);
            }

            return JSON.serializePretty(resultado);

        } catch (Exception ex) {
            return 'ERRO: ' + ex.getMessage();
        }
    }

    public class Resultado{
        String idSap {get; set;}
        String idVindi {get; set;}
        String documento {get; set;}
        List<LinhaCotacao> linhasCotacao {get; set;}
        List<ItemManutencao> itensManutencao {get; set;}
    }

    public class LinhaCotacao{
        String idVindi {get; set;}
        String docEntryBaixa {get; set;}
        String assinatura {get; set;}
    }

    public class ItemManutencao{
        String idVindi {get; set;}
        String docEntryBaixa {get; set;}
        String assinatura {get; set;}
        String idFatura {get; set;}
        Decimal valorLiquido {get; set;}
    }
}