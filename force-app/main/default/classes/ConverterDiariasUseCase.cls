/**
 * @Author: Gabriel Oliveira
 * @Descrição: Classe responsável pelo processo de conversão de diárias da Montreal.
 ************* Para o MVP, a conversão também será responsável pelo processo de marcação de reservas,
 ************* utilizando um record type diferente no objeto de Resgate
 * @Data: 19/01/2022
 */

public class ConverterDiariasUseCase {

    public static final String PAGO = 'paid';

    FaturaVindiCallout faturaVindiCallout;
    CaseRepository caseRepo;
    SubscriptionRepository subscriptionRepo;
    ResgateRepository resgateRepo;
    AssetRepository assetRepo;

    public ConverterDiariasUseCase() {
        this.faturaVindiCallout = new FaturaVindiCallout();
        this.caseRepo = new CaseRepository();
        this.subscriptionRepo = new SubscriptionRepository();
        this.resgateRepo = new ResgateRepository();
        this.assetRepo = new AssetRepository();
    }

    public DetalhesAssinaturaDTO consultarAssinaturas(String resgateId) {
        Resgate__c resgate = this.resgateRepo.obterPorId(resgateId);
        Case caso = this.caseRepo.obterPorId(resgate.Caso__c);
        List<SBQQ__Subscription__c> assinaturas = this.subscriptionRepo.obterPor(caso.AccountId);

        DetalhesAssinaturaDTO detalhesAssinaturaDTO = new DetalhesAssinaturaDTO();
        detalhesAssinaturaDTO.converterDa(assinaturas);

        return detalhesAssinaturaDTO;
    }

    public void vincularAssetsEscolhidosAoResgate(List<AssinaturaDTO> assinaturasDTO, String resgateId) {
        List<String> assinaturasIds = obterAssinaturasIds(assinaturasDTO);
        List<String> assetStatus = new List<String>{AssetPickListsValues.DISPONIVEL, AssetPickListsValues.EM_CONVERSAO};
        List<Asset> assets = this.assetRepo.obterPor(assinaturasIds, assetStatus);
        Map<AssinaturaDTO, List<Asset>> assetsPorAssinaturaDTOMap = preencherMapaDeAssetsPorAssinatura(assinaturasDTO, assets);
        List<Asset> assetsAAtualizar = new List<Asset>();

        for(AssinaturaDTO assinaturaDTO : assetsPorAssinaturaDTOMap.keySet()) {
            List<Asset> assetsPorAssinaturaDTO = assetsPorAssinaturaDTOMap.get(assinaturaDTO);

            Integer assetsConvertidos = 0;
            for(Asset asset : assetsPorAssinaturaDTO) {
                if(assetsConvertidos < assinaturaDTO.diariasAUtilizar) {
                    asset.status = AssetPickListsValues.EM_CONVERSAO;
                    asset.Resgate__c = resgateId;
                    assetsConvertidos++;
                } else {
                    asset.status = AssetPickListsValues.DISPONIVEL;
                    asset.Resgate__c = null;
                }
                assetsAAtualizar.add(asset);
            }
        }
        assetRepo.atualizar(assetsAAtualizar);
    }

    public List<String> obterAssinaturasIds(List<AssinaturaDTO> assinaturasDTO) {
        List<String> assinaturasIds = new List<String>();
        for (AssinaturaDTO assinaturaDTO : assinaturasDTO) {
            assinaturasIds.add(assinaturaDTO.Id);
        }
        return assinaturasIds;
    }

    public AssinaturaDTO obterAssinaturaDo(List<AssinaturaDTO> assinaturasDTO, Asset asset) {
        AssinaturaDTO assinaturaDTOReturn;
        for(AssinaturaDTO assinaturaDTO : assinaturasDTO) {
            if(assinaturaDTO.Id == asset.SBQQ__CurrentSubscription__c) {
                assinaturaDTOReturn = assinaturaDTO;
                break;
            }
        }
        return assinaturaDTOReturn;
    }

    public Map<AssinaturaDTO, List<Asset>> preencherMapaDeAssetsPorAssinatura(List<AssinaturaDTO> assinaturasDTO, List<Asset> assets) {
        Map<AssinaturaDTO, List<Asset>> assetsPorAssinaturaDTOMap = new Map<AssinaturaDTO, List<Asset>>();
        for (Asset asset : assets) {
            AssinaturaDTO assinaturaDTO = obterAssinaturaDo(assinaturasDTO, asset);
            if(assetsPorAssinaturaDTOMap.containsKey(assinaturaDTO)) {
                assetsPorAssinaturaDTOMap.get(assinaturaDTO).add(asset);
            } else {
                assetsPorAssinaturaDTOMap.put(assinaturaDTO, new List<Asset>{asset});
            }
        }
        return assetsPorAssinaturaDTOMap;
    }

    public FaturaDTO consultarPagamento(String resgateId) {
        Resgate__c resgate = this.resgateRepo.obterPorId(resgateId);
        Case caso = this.caseRepo.obterPorId(resgate.Caso__c);
        List<String> assetStatus = new List<String>{AssetPickListsValues.EM_CONVERSAO};
        List<Asset> assets = this.assetRepo.obterPor(resgate, assetStatus);

        FaturaVindiCallout.FaturaAvulsaResponse billResponse = this.faturaVindiCallout.consultarFatura(resgate.IdVindiFatura__c);
        FaturaDTO faturaDTO = new FaturaDTO();

        if (!billResponse.integrouComSucesso()) {
            this.faturaVindiCallout.salvarLogs(resgate.Conta__c);
            return faturaDTO.ocorreuExcecao();
        }

        faturaDTO.converterDa(billResponse.bill);
        List<Asset> assetsAAtualizar = new List<Asset>();

        if(billResponse.bill.status == PAGO) {
            resgate.Status__c = ResgatePickListsValues.CONCLUIDO;
            caso.Status = CasePickListsValues.FINALIZADO;
            for (Asset asset : assets) {
                asset.Status = AssetPickListsValues.CONVERTIDO;
                asset.Data_de_Utilizacao__c = Date.today();
                assetsAAtualizar.add(asset);
            }
            this.assetRepo.atualizar(assetsAAtualizar);
            this.resgateRepo.atualizar(resgate);
            this.caseRepo.atualizar(caso);
        }

        this.faturaVindiCallout.salvarLogs(resgate.Conta__c);

        return faturaDTO;
    }

    public class FaturaDTO {
        @AuraEnabled public String formaPagamento {get; set;}
        @AuraEnabled public String statusPagamento {get; set;}
        @AuraEnabled public Boolean pagamentoRealizado {get; set;}
        @AuraEnabled public String valor {get; set;}
        @AuraEnabled public Boolean ocorreuExcecao {get; set;}

        public void converterDa(FaturaVindiCallout.BillExtension bill) {
            this.formaPagamento = bill.charges[0].payment_method.code;
            this.statusPagamento = bill.status;
            if(bill.status == PAGO) {
                pagamentoRealizado = true;
            }
            this.valor = 'R$ ' + bill.amount.replace('.', ',');
        }

        public FaturaDTO ocorreuExcecao() {
            this.ocorreuExcecao = true;
            return this;
        }
    }

    public class DetalhesAssinaturaDTO {
        @AuraEnabled public List<AssinaturaDTO> assinaturasDTO {get; set;}
        @AuraEnabled public Decimal valorCreditoTotal {get; set;}
        @AuraEnabled public String valorCreditoTotalEmString {get; set;}
        @AuraEnabled public Boolean naoPossuiDiariasDisponiveis {get; set;}
        AssetRepository assetRepo;

        public DetalhesAssinaturaDTO() {
            this.assinaturasDTO = new List<AssinaturaDTO>();
            this.assetRepo = new AssetRepository();
            this.valorCreditoTotal = 0;
            this.valorCreditoTotalEmString = 'R$ 0,00';
        }

        public List<String> obterAssinaturasIds(List<SBQQ__Subscription__c> assinaturas) {
            List<String> assinaturasIds = new List<String>();
            for (SBQQ__Subscription__c assinatura : assinaturas) {
                assinaturasIds.add(assinatura.Id);
            }
            return assinaturasIds;
        }

        public SBQQ__Subscription__c obterSubscriptionDo(List<SBQQ__Subscription__c> assinaturas, Asset asset) {
            SBQQ__Subscription__c assinaturaReturn;
            for(SBQQ__Subscription__c assinatura : assinaturas) {
                if(assinatura.Id == asset.SBQQ__CurrentSubscription__c) {
                    assinaturaReturn = assinatura;
                    break;
                }
            }
            return assinaturaReturn;
        }

        public Map<SBQQ__Subscription__c, List<Asset>> preencherMapaDeAssetsPorAssinatura(List<SBQQ__Subscription__c> assinaturas, List<Asset> assets) {
            Map<SBQQ__Subscription__c, List<Asset>> assetsPorAssinaturaMap = new Map<SBQQ__Subscription__c, List<Asset>>();
            for (Asset asset : assets) {
                SBQQ__Subscription__c sub = obterSubscriptionDo(assinaturas, asset);
                if(assetsPorAssinaturaMap.containsKey(sub)) {
                    assetsPorAssinaturaMap.get(sub).add(asset);
                } else {
                    assetsPorAssinaturaMap.put(sub, new List<Asset>{asset});
                }
            }
            return assetsPorAssinaturaMap;
        }

        public Integer quantidadeDeAssets(List<Asset> assets, String status) {
            Integer totalAssets = 0;
            for(Asset asset: assets) {
                if(asset.Status == status) {
                    totalAssets++;
                }
            }
            return totalAssets;
        }

        public void converterDa(List<SBQQ__Subscription__c> assinaturas) {
            List<String> assinaturasIds = obterAssinaturasIds(assinaturas);
            List<Asset> assets = this.assetRepo.obterPor(assinaturasIds, new List<String>{AssetPickListsValues.DISPONIVEL, AssetPickListsValues.EM_CONVERSAO});
            if(assets.isEmpty()) {
                this.naoPossuiDiariasDisponiveis = true;
                return;
            }

            Map<SBQQ__Subscription__c, List<Asset>> assetsPorAssinaturaMap = preencherMapaDeAssetsPorAssinatura(assinaturas, assets);

            for (SBQQ__Subscription__c assinatura : assetsPorAssinaturaMap.keySet()) {
                AssinaturaDTO assinaturaDTO = new AssinaturaDTO();
                assinaturaDTO.id = assinatura.Id;
                assinaturaDTO.nomeAssinatura = assinatura.Name;
                assinaturaDTO.nomeProduto = assinatura.SBQQ__ProductName__c;

                List<Asset> assetsPorAssinatura = assetsPorAssinaturaMap.get(assinatura);
                assinaturaDTO.diariasAUtilizar = quantidadeDeAssets(assetsPorAssinatura, AssetPickListsValues.EM_CONVERSAO);
                assinaturaDTO.diariasDisponiveis = quantidadeDeAssets(assetsPorAssinatura, AssetPickListsValues.DISPONIVEL) + assinaturaDTO.diariasAUtilizar;

                assinaturaDTO.valorUnitario = assinatura.SBQQ__Product__r.Valor_Maximo__c.setScale(2);
                assinaturaDTO.valorUnitarioEmString = 'R$ ' + assinaturaDTO.valorUnitario.format();

                assinaturaDTO.dataInicial = assinatura.SBQQ__StartDate__c.format();
                assinaturaDTO.dataFinal = assinatura.SBQQ__EndDate__c.format();
                assinaturaDTO.valorCredito = assinaturaDTO.valorUnitario * assinaturaDTO.diariasAUtilizar;
                assinaturaDTO.valorCreditoEmString = assinaturaDTO.valorCredito == 0 ? 'R$ 0,00' : 'R$ ' + assinaturaDTO.valorCredito?.format();

                assinaturasDTO.add(assinaturaDTO);
            }
        }
    }

    public class AssinaturaDTO {
        @AuraEnabled public String id {get; set;}
        @AuraEnabled public String nomeAssinatura {get; set;}
        @AuraEnabled public String nomeProduto {get; set;}
        @AuraEnabled public Integer diariasDisponiveis {get; set;}
        @AuraEnabled public Integer diariasAUtilizar {get; set;}
        @AuraEnabled public Decimal valorUnitario {get; set;}
        @AuraEnabled public String valorUnitarioEmString {get; set;} 
        @AuraEnabled public String dataInicial {get; set;}
        @AuraEnabled public String dataFinal {get; set;}
        @AuraEnabled public Decimal valorCredito {get; set;}
        @AuraEnabled public String valorCreditoEmString {get; set;}
    }
}