//ConsultaRelacionamentoDePagamentoTest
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

            if(linhas.size() > 0){
                resultado.idSap     = linhas[0]?.SBQQ__Quote__r?.SBQQ__Account__r?.Id_SAP_txt__c ?? linhas[0]?.SBQQ__Quote__r?.SBQQ__Account__r?.Id_SAP__c;
                resultado.idVindi   = linhas[0]?.SBQQ__Quote__r?.SBQQ__Account__r?.Id_Vindi__c;
                resultado.documento = linhas[0]?.SBQQ__Quote__r?.SBQQ__Account__r?.Numero_do_Documento_1__c;
            }else {
                resultado.idSap     = itens[0]?.Conta__r?.Id_SAP_txt__c ?? itens[0]?.Conta__r?.Id_SAP__c;
                resultado.idVindi   = itens[0]?.Conta__r?.Id_Vindi__c;
                resultado.documento = itens[0]?.Conta__r?.Numero_do_Documento_1__c;
            }

            resultado.linhasCotacao   = new List<LinhaCotacao>();
            resultado.itensManutencao = new List<ItemManutencao>();

            for (SBQQ__QuoteLine__c linha : linhas) {

                if(linha.SBQQ__Subscriptions__r.size() > 0){
                    LinhaCotacao linhaCotacao = new LinhaCotacao();
                    linhaCotacao.idVindi      = linha.IdVindiItemAssinatura__c;
                    linhaCotacao.docEntryBaixa = linha.DocEntry__c;
                    linhaCotacao.assinatura    = linha.SBQQ__Subscriptions__r[0].Name;

                    resultado.linhasCotacao.add(linhaCotacao);
                }
                
            }

            for (Item_de_manutencao__c item : itens) {

                ItemManutencao itemManutencao = new ItemManutencao();
                itemManutencao.idVindi        = item.IdVindi__c;
                itemManutencao.docEntryBaixa  = item.DocEntry__c ?? item.DocEntryRef__c;
                itemManutencao.assinatura     = item.Assinatura__r.Name;
                itemManutencao.idFatura       = item.IdFaturaVindi__c;
                itemManutencao.valorLiquido   = item.ValorLiquido__c ?? 0;

                resultado.itensManutencao.add(itemManutencao);
            }

            return JSON.serializePretty(resultado);

        } catch (Exception ex) {
            System.debug(ex.getMessage());
            System.debug(ex.getStackTraceString());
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