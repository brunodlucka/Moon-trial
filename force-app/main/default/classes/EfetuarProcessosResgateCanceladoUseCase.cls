/**
 * @Author: Gabriel Oliveira / John Soares
 * @Descrição: Handler pra tratar Resgates cancelados
 * @Data: 01/02/2022
 */

public class EfetuarProcessosResgateCanceladoUseCase {
    List<Resgate__c> baseNewRecordList;
    Map<Id, Resgate__c> baseOldRecordMap;
    List<Resgate__c> resgatesCancelado;

    public EfetuarProcessosResgateCanceladoUseCase(List<Resgate__c> newRecordList, Map<Id, Resgate__c> oldRecordMap) {
        this.baseNewRecordList = newRecordList;
        this.baseOldRecordMap = oldRecordMap;
        this.resgatesCancelado = new List<Resgate__c>();
    }
    
    private Boolean cancelouResgate(Resgate__c resgate) {
        return this.baseOldRecordMap.get(resgate.Id).Status__c != ResgatePickListsValues.CANCELADO && 
        resgate.Status__c == ResgatePickListsValues.CANCELADO;
    }

    public void executar() {
        try{
         	for(Resgate__c resgate : this.baseNewRecordList) {
                if(cancelouResgate(resgate)) {
                    this.resgatesCancelado.add(resgate);
                }
        	}	
        
            if(!this.resgatesCancelado.isEmpty()) {
                new DesvincularAssets(this.resgatesCancelado, this.baseOldRecordMap).executar();
                new DesvincularResgatesDeCredito(this.resgatesCancelado, this.baseOldRecordMap).executar();
            }   
        }catch(Exception ex) {
			new Log().excecao(ex);
        }   		 
    }
    
	private class DesvincularAssets {
    
        List<Resgate__c> newRecordList;
        Map<Id, Resgate__c> oldRecordMap;
        AssetRepository assetRepo;
    
        public DesvincularAssets(List<Resgate__c> newRecordList, Map<Id, Resgate__c> oldRecordMap) {
            this.newRecordList = newRecordList;
            this.oldRecordMap = oldRecordMap;
            this.assetRepo = new AssetRepository();
        }
    
        public void executar() {
            List<String> resgatesIds = obterResgatesIds(newRecordList);
            List<Asset> assetsEmConversaoOuReservados = this.assetRepo.obterPorResgates(resgatesIds, new List<String>{AssetPickListsValues.EM_CONVERSAO, AssetPickListsValues.RESERVADO});
            Map<Id, List<Asset>> assetsPorResgateMap = obterAssetsPorResgateMap(assetsEmConversaoOuReservados);
    
            List<Asset> assetsAAtualizar = new List<Asset>();
            for(Resgate__c resgate : this.newRecordList) {
                if(cancelouResgate(resgate)) {
                    List<Asset> assets = assetsPorResgateMap.get(resgate.Id);
                    assets = assets == null ? new List<Asset>() : assets;
                    assetsAAtualizar.addAll(desvincularAssetsDoResgate(assets));
                }
            }
            assetRepo.atualizar(assetsAAtualizar);
        }
    
        private List<Asset> desvincularAssetsDoResgate(List<Asset> assets) {
            for(Asset asset: assets) {
                asset.Status = AssetPickListsValues.DISPONIVEL;
                asset.Resgate__c = null;
                asset.Data_de_Utilizacao__c = null;
            }
            return assets;
        }
    
        private Boolean cancelouResgate(Resgate__c resgate) {
            return this.oldRecordMap.get(resgate.Id).Status__c != ResgatePickListsValues.CANCELADO && 
            resgate.Status__c == ResgatePickListsValues.CANCELADO &&
            (resgate.RecordTypeId == ConfiguracaoEmpresaUtils.CONVERSAO_RT ||
            resgate.RecordTypeId == ConfiguracaoEmpresaUtils.RESERVA_RESGATE_RT);
        }
    
        private List<String> obterResgatesIds(List<Resgate__c> resgates) {
            List<String> resgatesIds = new List<String>();
            for(Resgate__c resgate : resgates) {
                if(cancelouResgate(resgate)) { 
					resgatesIds.add(resgate.Id);
                }
            }
            return resgatesIds;
        }
    
        private Map<Id, List<Asset>> obterAssetsPorResgateMap(List<Asset> assets) {
            Map<Id, List<Asset>> assetsPorResgateMap = new Map<Id, List<Asset>>();
            for (Asset asset : assets) {
                if (assetsPorResgateMap.containsKey(asset.Resgate__c)) {
                    assetsPorResgateMap.get(asset.Resgate__c).add(asset);
                } else {
                    assetsPorResgateMap.put(asset.Resgate__c, new List<Asset>{asset});
                }
            }
            return assetsPorResgateMap;
        }
    }
    
    private without sharing class DesvincularResgatesDeCredito {
        List<Resgate__c> newRecordList;
        Map<Id, Resgate__c> oldRecordMap;
        ResgateDeCreditoRepository resgateCreditoRepo;
    
        public DesvincularResgatesDeCredito(List<Resgate__c> newRecordList, Map<Id, Resgate__c> oldRecordMap) {
            this.newRecordList = newRecordList;
            this.oldRecordMap = oldRecordMap;
            this.resgateCreditoRepo = new ResgateDeCreditoRepository();
        }
    
        public void executar() {
            List<String> resgatesIds = obterResgatesIds(newRecordList);
            List<Resgate_de_Credito__c> resgatesCredito = this.resgateCreditoRepo.obterPorResgates(resgatesIds);
 			
            if(!resgatesCredito.isEmpty())
                this.resgateCreditoRepo.excluir(resgatesCredito);
        }

        private List<String> obterResgatesIds(List<Resgate__c> resgates) {
            List<String> resgatesIds = new List<String>();
            for(Resgate__c resgate : resgates) {
                if(cancelouResgateTipoConversao(resgate)) {
                    resgatesIds.add(resgate.Id);
                }                	
            }
            return resgatesIds;
        }
        
		private Boolean cancelouResgateTipoConversao(Resgate__c resgate) {
            return this.OldRecordMap.get(resgate.Id).Status__c != ResgatePickListsValues.CANCELADO && 
            resgate.Status__c == ResgatePickListsValues.CANCELADO &&
            resgate.RecordTypeId == ConfiguracaoEmpresaUtils.CONVERSAO_RT;
		}
    }
}