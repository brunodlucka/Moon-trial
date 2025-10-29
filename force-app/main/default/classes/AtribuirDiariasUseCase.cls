public class AtribuirDiariasUseCase {

    AssetRepository assetRepo;

    public AtribuirDiariasUseCase() {
        this.assetRepo = new AssetRepository();
    }

    public DetalhesassinaturaDTO consultarAssinaturas(String resgateId) {

        List<Asset> ativos = this.assetRepo.obterAtivosVinculadosAoResgate(resgateId);

        DetalhesAssinaturaDTO detalhesAssinaturaDTO = new DetalhesAssinaturaDTO(resgateId);
        detalhesAssinaturaDTO.converterPorAtivos(ativos);

        return detalhesAssinaturaDTO;       
    }

    public class DetalhesAssinaturaDTO {

        @AuraEnabled public List<AssinaturaDTO> assinaturasDTO {get; set;}
        @AuraEnabled public Decimal valorCreditoTotal {get; set;}
        @AuraEnabled public String valorCreditoTotalEmString {get; set;}
        @AuraEnabled public String resgateId {get; set;}
        @AuraEnabled public String caseId { get; set; }

        public DetalhesAssinaturaDTO(String resgateId) {
            this.assinaturasDTO = new List<AssinaturaDTO>();
            this.valorCreditoTotal = 0;
            this.valorCreditoTotalEmString = 'R$ 0,00';
            this.resgateId = resgateId;
        }

        public void converterPorAtivos(List<Asset> ativos){

            Map<Id, List<Asset>> assinaturaAtivoMap = new Map<Id, List<Asset>>();
            preencherMapaDeAssetsPorAssinatura(ativos,assinaturaAtivoMap);

            for (Id assinatura : assinaturaAtivoMap.keySet()){

                AssinaturaDTO assinaturaDTO = new AssinaturaDTO();
                assinaturaDTO.id             = assinatura;
                assinaturaDTO.nomeAssinatura = assinaturaAtivoMap.get(assinatura)[0].SBQQ__CurrentSubscription__r.Name;
                assinaturaDTO.nomeProduto    = assinaturaAtivoMap.get(assinatura)[0].SBQQ__CurrentSubscription__r.SBQQ__ProductName__c;

                assinaturaDTO.diariasUtilizadas = assinaturaAtivoMap.get(assinatura).size();
                assinaturaDTO.diariasAUtilizar  = assinaturaAtivoMap.get(assinatura).size();

                assinaturaDTO.valorUnitario         = assinaturaAtivoMap.get(assinatura)[0].SBQQ__CurrentSubscription__r.SBQQ__Product__r.Valor_Maximo__c.setScale(2);
                assinaturaDTO.valorUnitarioEmString = 'R$ ' + assinaturaDTO.valorUnitario.format();

                assinaturaDTO.dataInicial = assinaturaAtivoMap.get(assinatura)[0].SBQQ__CurrentSubscription__r.SBQQ__StartDate__c.format();
                assinaturaDTO.dataFinal   = assinaturaAtivoMap.get(assinatura)[0].SBQQ__CurrentSubscription__r.SBQQ__EndDate__c.format();
                
                assinaturaDTO.valorCredito = assinaturaDTO.valorUnitario * assinaturaDTO.diariasAUtilizar;
                assinaturaDTO.valorCreditoEmString = assinaturaDTO.valorCredito == 0 ? 'R$ 0,00' : 'R$ ' + assinaturaDTO.valorCredito?.format();

                assinaturasDTO.add(assinaturaDTO);

            }
            

        }

        public void preencherMapaDeAssetsPorAssinatura(List<Asset> ativos, Map<Id, List<Asset>> assinaturaAtivoMap){
            for (Asset ativo : ativos) {

                if(assinaturaAtivoMap.containsKey(ativo.SBQQ__CurrentSubscription__c)){
                    assinaturaAtivoMap.get(ativo.SBQQ__CurrentSubscription__c).add(ativo);
                }else {
                    assinaturaAtivoMap.put(ativo.SBQQ__CurrentSubscription__c, new List<Asset>{ativo});
                }
            }
        }
    }
    
    public class AssinaturaDTO {
        @AuraEnabled public String id {get; set;}
        @AuraEnabled public String nomeAssinatura {get; set;}
        @AuraEnabled public String nomeProduto {get; set;}
        @AuraEnabled public Integer diariasUtilizadas {get; set;}
        @AuraEnabled public Integer diariasAUtilizar {get; set;}
        @AuraEnabled public Decimal valorUnitario {get; set;}
        @AuraEnabled public String valorUnitarioEmString {get; set;} 
        @AuraEnabled public String dataInicial {get; set;}
        @AuraEnabled public String dataFinal {get; set;}
        @AuraEnabled public Decimal valorCredito {get; set;}
        @AuraEnabled public String valorCreditoEmString {get; set;}
        @AuraEnabled public Decimal valorTotalMulta {get; set;}
    }
}