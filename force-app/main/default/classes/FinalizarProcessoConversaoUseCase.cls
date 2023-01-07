/**
 * @Author: Gabriel Oliveira 
 * @Descrição: Trigger referente ao processo de Conversão de Diárias.
 ************* Esta Classe é responsável por alterar automaticamente o Status do Resgate para Concluído e dos Assets para Convertido
 ************* quando o Status do Resgate for alterado para Aguardando Pagamento e a diferença a pagar seja menor que 5 reais.
 ************* Caso a diferença seja maior que 5 reais, será gerada uma fatura na Vindi e o Status do Resgate
 ************* será mantido em Aguardando Pagamento até que seja realizada a Consulta de Pagamento e o retorno seja igual a pago.
 ************* A classe responsável por gerar Fatura na Vindi é a FaturaVindiConversaoUseCase
 * @Data: 01/02/2022
 */

public class FinalizarProcessoConversaoUseCase {
    List<Resgate__c> newRecordList;
    Map<Id, Resgate__c> oldRecordMap;
    AssetRepository assetRepo;
    CaseRepository caseRepo;

    public FinalizarProcessoConversaoUseCase(List<Resgate__c> newRecordList, Map<Id, Resgate__c> oldRecordMap) {
        this.newRecordList = newRecordList;
        this.oldRecordMap = oldRecordMap;
        this.assetRepo = new AssetRepository();
        this.caseRepo = new CaseRepository();
    }

    public void executar() {
        Map<Id,Case> casosMap = new Map<Id,Case>(this.caseRepo.obterPorIds(obterCasosIds()));
        List<Case> casosAAtualizar = new List<Case>();
        List<Asset> assetsAAtualizar = new List<Asset>();
        List<Asset> assets = this.assetRepo.obterPorResgates(obterResgatesIds(), new List<String>{AssetPickListsValues.EM_CONVERSAO});

        for(Resgate__c resgate : this.newRecordList) {
            if(String.isBlank(resgate.Caso__c)) {return;}
            Case caso = casosMap.get(resgate.Caso__c);

            if(atendeRequisitosParaFinalizarResgate(resgate, this.oldRecordMap)) {
                if(!atendeRequisitoParaConverterDiarias(resgate, assets)) {
                    resgate.addError('Atenção! Foram convertidas mais diárias que o necessário.');
                }

                resgate.Status__c = ResgatePickListsValues.CONCLUIDO;
                assetsAAtualizar = converterAssets(assets);
                caso.Status = CasePickListsValues.FINALIZADO;
                casosAAtualizar.add(caso);
            }
        }
        this.caseRepo.atualizar(casosAAtualizar);
        this.assetRepo.atualizar(assetsAAtualizar);
    }

    private Boolean atendeRequisitosParaFinalizarResgate(Resgate__c resgate, Map<Id, Resgate__c> oldRecordMap) {
        return oldRecordMap.get(resgate.Id).Status__c != ResgatePickListsValues.AGUARDANDO_PAGAMENTO && 
            resgate.Status__c == ResgatePickListsValues.AGUARDANDO_PAGAMENTO && 
            String.isBlank(resgate.IdVindiFatura__c) &&
            resgate.Diferenca__c <= Decimal.valueOf(ConfiguracaoEmpresaUtils.obterDiferencaValorConversao()) &&
            resgate.RecordTypeId == ConfiguracaoEmpresaUtils.CONVERSAO_RT;
    }

    private Boolean atendeRequisitoParaConverterDiarias(Resgate__c resgate, List<Asset> assets) {
        Decimal valorDiariaMaisBarata = 0;
        for (Asset asset : assets) {
            if (asset.Resgate__c == resgate.Id) {
                if (valorDiariaMaisBarata == 0 || asset.Valor_de_resgate__c < valorDiariaMaisBarata) {
                    valorDiariaMaisBarata = asset.Valor_de_resgate__c;
                }
            }
        }
        return (valorDiariaMaisBarata + resgate.Valor_do_pacote__c) > resgate.Credito_convertido__c;
    }

    public List<String> obterCasosIds() {
        List<String> casosIds = new List<String>();

        for (Resgate__c resgate : this.newRecordList) {
            if(resgate.Caso__c != null) {
                casosIds.add(resgate.Caso__c);
            }
        }
        return casosIds;
    }

    public List<String> obterResgatesIds() {
        List<String> resgatesIds = new List<String>();

        for (Resgate__c resgate : this.newRecordList) {
            resgatesIds.add(resgate.Id);
        }
        return resgatesIds;
    }

    public List<Asset> converterAssets(List<Asset> assets) {
        for (Asset asset : assets) {
            asset.Status = AssetPickListsValues.CONVERTIDO;
            asset.Data_de_Utilizacao__c = Date.today();
        }
        return assets;
    }
}