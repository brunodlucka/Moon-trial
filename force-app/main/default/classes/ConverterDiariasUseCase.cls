/**
 * @Author: Gabriel Oliveira
 * @Descrição: Classe responsável pelo processo de conversão de diárias da Montreal.
 ************* Para o MVP, a conversão também será responsável pelo processo de marcação de reservas,
 ************* utilizando um record type diferente no objeto de Resgate
 * @Data: 19/01/2022
 */

public class ConverterDiariasUseCase {

    public static final String PAGO = 'paid';
    public static final String DESCRICAO_ABATIMENTO = 'Crédito lançado via processo de Abatimento de Faturas com Diárias Renovadas.';

    FaturaVindiCallout faturaVindiCallout;
    CaseRepository caseRepo;
    SubscriptionRepository subscriptionRepo;
    ResgateRepository resgateRepo;
    AssetRepository assetRepo;

    Boolean buscarApenasRenovadas = false;

    public ConverterDiariasUseCase() {
        this.faturaVindiCallout = new FaturaVindiCallout();
        this.caseRepo = new CaseRepository();
        this.subscriptionRepo = new SubscriptionRepository();
        this.resgateRepo = new ResgateRepository();
        this.assetRepo = new AssetRepository();
    }

    public ConverterDiariasUseCase setBuscarApenasRenovadas(){
        this.buscarApenasRenovadas = true;
        return this;
    }

    public DetalhesAssinaturaDTO consultarAssinaturas(String resgateId) {

        System.debug('[CONSULTAR ASSINATURAS] resgateId -> ' + resgateId);

        Resgate__c resgate = this.resgateRepo.obterPorId(resgateId);
        Case caso = this.caseRepo.obterPorId(resgate.Caso__c);

        System.debug('[CONSULTAR ASSINATURAS] resgate -> ' + resgate);
        System.debug('[CONSULTAR ASSINATURAS] caso -> ' + caso);
        System.debug('[CONSULTAR ASSINATURAS] caso.AccountId -> ' + caso.AccountId);
        System.debug('[CONSULTAR ASSINATURAS] this.buscarApenasRenovadas -> ' + this.buscarApenasRenovadas);

        List<SBQQ__Subscription__c> assinaturas = this.buscarApenasRenovadas ? this.subscriptionRepo.obterAssinaturasRenovadasPor(caso.AccountId) : this.subscriptionRepo.obterPor(caso.AccountId);

        System.debug('[CONSULTAR ASSINATURAS] assinaturas -> ' + assinaturas);

        DetalhesAssinaturaDTO detalhesAssinaturaDTO = new DetalhesAssinaturaDTO();
        detalhesAssinaturaDTO.converterDa(assinaturas);

        System.debug('[CONSULTAR ASSINATURAS] detalhesAssinaturaDTO -> ' + detalhesAssinaturaDTO);

        return detalhesAssinaturaDTO;
    }

    public void vincularAssetsEscolhidosAoResgate(List<AssinaturaDTO> assinaturasDTO, String resgateId) {
        List<String> assinaturasIds = obterAssinaturasIds(assinaturasDTO);
        List<String> assetStatus = new List<String>{AssetPickListsValues.DISPONIVEL};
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

    public String realizarAbatimentoDeFaturasEmAberto(DetalhesAssinaturaDTO detalhesAssinaturaDTO, String resgateId, String casoId) {

        List<Id> assinaturasIds = new List<Id>();
        for (AssinaturaDTO assinaturaDTO : detalhesAssinaturaDTO.assinaturasDTO) {
            assinaturasIds.add(assinaturaDTO.Id);
        }

        List<SBQQ__Subscription__c> assinaturas = new SubscriptionRepository().obterPorId(assinaturasIds); // SBQQ__QuoteLine__r.IdVindiItemAssinatura__c
        Set<String> idsVindiItensSet = montarSetVindiItens(assinaturas);
        Map<String, SBQQ__Subscription__c> vindiItemAssinaturaMap = montarMapVindiItemAssinatura(assinaturas);
        Map<String, Decimal> vindiItemValorAbatidoMap = new Map<String, Decimal>();

        CartaDeCreditoRepository cartaRepo = new CartaDeCreditoRepository();
        ResgateDeCreditoRepository resgateCreditoRepo = new ResgateDeCreditoRepository();
        Log log = new Log();

        Map<String, List<FaturaVindiCallout.MovementResponse>> productItemMovementListMap = new Map<String, List<FaturaVindiCallout.MovementResponse>>();
        Map<String, FaturaVindiCallout.MovementResponse> billIdMovementMap = new Map<String, FaturaVindiCallout.MovementResponse>();
        Set<String> IdsVindiItensUtilizados = new Set<String>();
        Decimal valorResgatado = 0;

        Case casoRelacionado = new CaseRepository().obterPorId(casoId);
        Resgate__c resgate = new ResgateRepository().obterPorId(resgateId);

        CartaDeCreditoFactory.Parametros parametrosCarta = new CartaDeCreditoFactory.Parametros();
        parametrosCarta.caso = casoRelacionado;
        parametrosCarta.credito = detalhesAssinaturaDTO.valorCreditoTotal;

        Carta_de_Credito__c cartaCredito = new CartaDeCreditoFactory(parametrosCarta).criarCartaDeCreditoAbatimento();


        String assinaturaVindiId = casoRelacionado.Account.Id_Assinatura_Vindi__c;
        FaturaVindiCallout.BillResponse billResponse = new FaturaVindiCallout.BillResponse();
        

        FaturaVindiCallout faturaVindiCallout = new FaturaVindiCallout(log).setOrdenacao('asc');
        billResponse = faturaVindiCallout.consultarFaturasEmAbertoPorAssinatura(assinaturaVindiId);

        CobrancaVindiCallout cobrancaVindiCallout = new CobrancaVindiCallout(log);
        Map<String,Boolean> billIdCobrancaCanceladaMap = new Map<String,Boolean>();

        Decimal saldo = detalhesAssinaturaDTO.valorCreditoTotal;
        Decimal saldoConsumido = 0;

        if(!(saldo > 0)) throw new GenericException('Valor de Credito não pode ser zero.');

        Map<String, List<AbatimentoFaturasIntegracaoSAPUseCase.DetalhesAbatimentoDTO>> productIdDetalhesAbatimentoMap = new Map<String, List<AbatimentoFaturasIntegracaoSAPUseCase.DetalhesAbatimentoDTO>>();
        List<String> billIdsParaEmitirCobranca = new List<String>();

        for(FaturaVindiCallout.BillExtension fatura : billResponse.bills) {

            Decimal valorFatura = Decimal.valueOf(fatura.amount);
            Decimal valorParaAbater = valorFatura <= saldo ? valorFatura : saldo;
            Boolean abatimentoTotal = (valorFatura == valorParaAbater);

            FaturaVindiCallout.MovementResponse movimentoFinanceiro = new FaturaVindiCallout.MovementResponse();

            if(!billIdCobrancaCanceladaMap.containsKey(fatura.id)){
                billIdCobrancaCanceladaMap.put(fatura.id, true);
                for(FaturaVindiCallout.Charge charge : fatura.charges) {
                    if(charge.status == 'pending'){
                        Boolean cobrancaCancelada = cobrancaVindiCallout.cancelarCobranca(charge.id);
                    }
                }
            }
            
            movimentoFinanceiro = faturaVindiCallout.abaterFatura(fatura.id, valorParaAbater, DESCRICAO_ABATIMENTO);

            if(!movimentoFinanceiro.falhaNaChamada()){

                if(!abatimentoTotal) billIdsParaEmitirCobranca.add(fatura.id);

                saldoConsumido += valorParaAbater;
                saldo -= valorParaAbater;

                billIdMovementMap.put(fatura.id, movimentoFinanceiro);

                Decimal valorAbatido = valorParaAbater;

                for(FaturaVindiCallout.BillItem billItem : fatura.bill_items) {

                    if(idsVindiItensSet.contains(billItem.product_item.id)){

                        IdsVindiItensUtilizados.add(billItem.product_item.id);

                        AbatimentoFaturasIntegracaoSAPUseCase.DetalhesAbatimentoDTO detalhes = new AbatimentoFaturasIntegracaoSAPUseCase.DetalhesAbatimentoDTO();
                        detalhes.idFatura = fatura.Id;
                        detalhes.idProductItem = billItem.product_item.id;
                        detalhes.ciclo = Integer.valueOf(fatura.period.cycle);
                        detalhes.abatimentoTotal = abatimentoTotal;
                        detalhes.valorAbatido = Decimal.valueOf(billItem.amount);

                        if(!abatimentoTotal){
                            detalhes.valorAbatido = valorAbatido > Decimal.valueOf(billItem.amount) ? Decimal.valueOf(billItem.amount) : valorAbatido;
                            valorAbatido -= detalhes.valorAbatido;
                        }

                        if(productItemMovementListMap.containsKey(billItem.product_item.id)){
                            productItemMovementListMap.get(billItem.product_item.id).add(movimentoFinanceiro);
                        }else {
                            productItemMovementListMap.put(billItem.product_item.id, new List<FaturaVindiCallout.MovementResponse>{movimentoFinanceiro});
                        }

                        if(vindiItemValorAbatidoMap.containsKey(billItem.product_item.id)){
                            vindiItemValorAbatidoMap.put(billItem.product_item.id, vindiItemValorAbatidoMap.get(billItem.product_item.id) + detalhes.valorAbatido);
                        }else {
                            vindiItemValorAbatidoMap.put(billItem.product_item.id, detalhes.valorAbatido);
                        }

                        if(productIdDetalhesAbatimentoMap.containsKey(billItem.product_item.id)){
                            productIdDetalhesAbatimentoMap.get(billItem.product_item.id).add(detalhes);
                        }else {
                            productIdDetalhesAbatimentoMap.put(billItem.product_item.id, new List<AbatimentoFaturasIntegracaoSAPUseCase.DetalhesAbatimentoDTO>{detalhes});
                        }   

                        if(valorAbatido == 0) break;
                    }
                }

            } 
            
            if(saldo == 0) break;
            
        }

        cartaRepo.cadastrar(cartaCredito);
        log.salvar();
        casoRelacionado.Status = CasePickListsValues.FINALIZADO;
        new CaseRepository().atualizar(casoRelacionado);

        if(saldoConsumido > 0){

            List<SBQQ__Subscription__c> assinaturasParaAtualizar = new List<SBQQ__Subscription__c>();

            for (Id assinaturaId : assinaturasIds) {
                SBQQ__Subscription__c assinaturaParaAtualizar = new SBQQ__Subscription__c();
                assinaturaParaAtualizar.Id = assinaturaId;
                assinaturaParaAtualizar.AssinaturaUtilizadaParaAbatimento__c = true;
                assinaturasParaAtualizar.add(assinaturaParaAtualizar);
            }

            if(assinaturasParaAtualizar.size() > 0) subscriptionRepo.atualizar(assinaturasParaAtualizar);

            List<Resgate_de_Credito__c> resgatesDeCreditoParaCriar = new List<Resgate_de_Credito__c>();
            Map<String, Resgate_de_Credito__c> linhaResgateCreditoMap = new Map<String, Resgate_de_Credito__c>();

            for (String vindiItem : IdsVindiItensUtilizados) {
                
                Decimal valorResgatadoCredito = vindiItemValorAbatidoMap.containsKey(vindiItem) ? vindiItemValorAbatidoMap.get(vindiItem) : 0;
                Id contaId = vindiItemAssinaturaMap.containsKey(vindiItem) ? vindiItemAssinaturaMap.get(vindiItem).SBQQ__Account__c : null;
                Id linhaCotacaoId = vindiItemAssinaturaMap.containsKey(vindiItem) ? vindiItemAssinaturaMap.get(vindiItem).SBQQ__QuoteLine__c : null;
                String JSONDetalhes = productItemMovementListMap.containsKey(vindiItem) ? JSON.serialize(productItemMovementListMap.get(vindiItem)) : null;

                ResgateDeCreditoFactory.Parametros parametrosResgateCred = new ResgateDeCreditoFactory.Parametros();
                parametrosResgateCred.cartaCredito = cartaCredito;
                parametrosResgateCred.resgate = resgate;
                parametrosResgateCred.valorResgatado = valorResgatadoCredito;

                Resgate_de_Credito__c resgateDeCredito = new ResgateDeCreditoFactory(parametrosResgateCred).criarResgateDeCredito();
                resgateDeCredito.Conta__c = contaId;
                resgateDeCredito.QuoteLine__c = linhaCotacaoId;
                resgateDeCredito.DetalhesMovimentoFinanceiroVindi__c = JSONDetalhes;
                resgateDeCredito.RecordTypeId = ResgateDeCreditoTipoDeRegistro.ABATIMENTO_MENSALIDADE;
                resgatesDeCreditoParaCriar.add(resgateDeCredito);
                linhaResgateCreditoMap.put(linhaCotacaoId, resgateDeCredito);           
            }

            if(resgatesDeCreditoParaCriar.size() > 0) resgateCreditoRepo.cadastrar(resgatesDeCreditoParaCriar);

            atualizarAtivosConvertidos(resgateId);

            AbatimentoFaturasIntegracaoSAPUseCase.AbatimentoFaturasDTO abatimentoFaturasDTO = new AbatimentoFaturasIntegracaoSAPUseCase.AbatimentoFaturasDTO();
            abatimentoFaturasDTO.resgateId = resgateId;
            abatimentoFaturasDTO.cartaCredito = cartaCredito;
            abatimentoFaturasDTO.productIdDetalhesAbatimentoMap = productIdDetalhesAbatimentoMap;

            AbatimentoFaturasIntegracaoSAPUseCase integracaoSAPUseCase = new AbatimentoFaturasIntegracaoSAPUseCase();
            integracaoSAPUseCase.enfileirarIntegracao(abatimentoFaturasDTO);    
            
            if(billIdsParaEmitirCobranca.size() > 0){
                EmitirCobrancaNaFaturaUseCase emitirCobrancaUseCase = new EmitirCobrancaNaFaturaUseCase();
                emitirCobrancaUseCase.enfileirarIntegracao(billIdsParaEmitirCobranca, assinaturas[0].SBQQ__Account__c);
            }

        }

        return cartaCredito.Id;
        
    }

    private void atualizarAtivosConvertidos(String resgateId){
        List<Asset> ativos = assetRepo.obterAtivosVinculadosAoResgate(resgateId);
        List<Asset> ativosParaAtualizar = new List<Asset>();
        for (Asset ativo : ativos) {
            Asset ativoParaAtualizar = new Asset();
            ativoParaAtualizar.Id = ativo.Id;
            ativoParaAtualizar.Status = AssetPickListsValues.CONVERTIDO;
            ativosParaAtualizar.add(ativoParaAtualizar);
        }
        assetRepo.atualizar(ativosParaAtualizar);
    }

    public Map<String, SBQQ__Subscription__c> montarMapVindiItemAssinatura(List<SBQQ__Subscription__c> assinaturas){

        Map<String, SBQQ__Subscription__c> vindiItemAssinaturaMap = new Map<String, SBQQ__Subscription__c>();

        for (SBQQ__Subscription__c assinatura : assinaturas) {
            vindiItemAssinaturaMap.put(assinatura.SBQQ__QuoteLine__r.IdVindiItemAssinatura__c, assinatura);
        }

        return vindiItemAssinaturaMap;

    }

    public Set<String> montarSetVindiItens(List<SBQQ__Subscription__c> assinaturas){

        if(!(assinaturas.size() > 0)) return null;

        Set<String> vindiItensSet = new Set<String>();

        List<Id> accountIds = new List<Id>{assinaturas[0].SBQQ__Account__c};

        List<SBQQ__Subscription__c> assinaturasDaConta = subscriptionRepo.obterPor(accountIds);

        for (SBQQ__Subscription__c assinatura : assinaturasDaConta) {
            vindiItensSet.add(assinatura.SBQQ__QuoteLine__r.IdVindiItemAssinatura__c);
        }

        return vindiItensSet;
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
            List<Asset> assets = this.assetRepo.obterPor(assinaturasIds, new List<String>{AssetPickListsValues.DISPONIVEL});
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