/**
 * UseCase utilizada pra executar a redução de diárias de forma assincrona pela Trigger do Caso.
 * Utilizado no processo de aprovação da isenção de multa não compensatória na redução de diárias.  
 * Autor: Leonardo Barão
 * Data: 26/01/2024
 */
public class AprovarIsencaoMultaReducaoUseCase {
    List<Case> newRecordList;
    Map<Id, Case> oldRecordMap;

    AdministracaodeAssuntosRepository admAssuntosRepo;

    Log log;

    public AprovarIsencaoMultaReducaoUseCase(List<Case> newRecordList, Map<Id, Case> oldRecordMap) {
        this.newRecordList = newRecordList;
        this.oldRecordMap = oldRecordMap;
        this.log = new Log();
        this.admAssuntosRepo = new AdministracaodeAssuntosRepository();
    }

    public void executar() {
        for (Case caso : this.newRecordList) {
            if (atendeRequisitosDeExecucao(caso)) {
                efetuarReducaoAssinaturaAsync(caso.Id, caso.IsentarMulta__c);
            }
        }
    }

    private Boolean atendeRequisitosDeExecucao(Case caso) {
        return caso.Status == CasePickListsValues.FINALIZADO &&
                this.oldRecordMap.get(caso.Id).Status == CasePickListsValues.AGUARDANDO_APROVACAO &&
                caso.Assunto__c == this.admAssuntosRepo.obterPorIdExterno(IdExternoDeAdministracaodeAssuntos.REDUCAO_DE_DIARIAS)?.Id;
    }

    @future(callout=true)
    private static void efetuarReducaoAssinaturaAsync(Id casoId, Boolean aprovouIsencaoMulta) {
        new AprovarIsencaoMultaReducao(casoId, aprovouIsencaoMulta).iniciar();
    }

    public class AprovarIsencaoMultaReducao {
        Boolean aprovouIsencaoMulta = false;
        Case casoReducao;
        Log log;

        public AprovarIsencaoMultaReducao(Id casoId, Boolean aprovouIsencaoMulta) {
            if (aprovouIsencaoMulta != null && aprovouIsencaoMulta) {
                this.aprovouIsencaoMulta = true;
            }
            
            this.log = new Log();
            this.casoReducao = new CaseRepository().obterPorId(casoId);
        }

        public void iniciar() {
            try {
                new EfetuarReducaoAssinaturaUseCase(gerarParametrosDeProcesso(this.casoReducao)).iniciar();
            } catch (Exception ex) { 
                realizarRollBackAtivos();

                this.log.excecaoSemSalvar(ex);
                this.log.setCasoId(this.casoReducao?.Id);
                this.log.setContaId(this.casoReducao?.AccountId);
                this.log.salvar();
            }
        }

        private EfetuarReducaoAssinaturaUseCase.ParametroProcesso gerarParametrosDeProcesso(Case caso) {    
            List<CalculoValoresAssinaturaController.FlowInputs> inputCalculadoraList = new List<CalculoValoresAssinaturaController.FlowInputs>();
            CalculoValoresAssinaturaController.FlowInputs inputCalculadora = new CalculoValoresAssinaturaController.FlowInputs();
            inputCalculadora.assinaturaId = caso.Assinatura__c;
            inputCalculadora.diasAlterados = (Integer) caso.DiariasAlteradas__c;
            inputCalculadora.isentarMultaNaoCompensatoria = this.aprovouIsencaoMulta;
            inputCalculadora.isentarMultaPermanenciaMinima = false;
            inputCalculadora.tipoOperacao = 'REDUCAO';
            inputCalculadora.processoAprovacao = true;
            inputCalculadoraList.add(inputCalculadora);

            List<CalculoValoresAssinaturaController.FlowOutputs> outputCalculadoraList = CalculoValoresAssinaturaController.calcular(inputCalculadoraList);
            CalculoValoresAssinaturaController.FlowOutputs outputCalculadora = !outputCalculadoraList.isEmpty() ? outputCalculadoraList[0] : null;

            if (outputCalculadora == null) {
                throw new GenericException('Não foi possível obter os valores calculados para realizar a redução.'); 
            }

            EfetuarReducaoAssinaturaUseCase.ParametroProcesso params = new EfetuarReducaoAssinaturaUseCase.ParametroProcesso();
            params.assinaturaId = caso.Assinatura__c;
            params.casoId = caso.Id;
            params.cicloAtual = outputCalculadora.cicloAtual;
            params.credito = outputCalculadora.credito;
            params.diariasAlteradas = (Integer) caso.DiariasAlteradas__c;
            params.diariasContratadas = (Integer) caso.Assinatura__r.SBQQ__Quantity__c;
            params.multaNaoCompensatoria = outputCalculadora.multaNaoCompensatoria;
            params.multaNaoCompensatoriaIsentada = outputCalculadora.multaNaoCompensatoriaIsentada;
            params.multaPermanenciaMinima = outputCalculadora.multaPermanenciaMinima;
            params.novaMensalidade = outputCalculadora.novaMensalidade;
            params.novoValorTotal = outputCalculadora.novoValorTotal;
            params.tipoReducao = caso.TipoDeManutencao__c;
            params.totalCiclos = outputCalculadora.totalCiclos;
            params.processoAprovacao = true;
            params.valorPago = outputCalculadora.valorPago;
            params.ciclosPagos = outputCalculadora.ciclosPagos.intValue();

            return params;
        }    

        private void realizarRollBackAtivos() {
            AssetRepository assetRepository = new AssetRepository();
            Contrato_Pai__c contratoPai = new ContratoPaiRepository().obterPor(this.casoReducao?.AccountId);

            List<Asset> ativosList = assetRepository.obterPorManutencaoTemporaria(this.casoReducao?.Assinatura__c, new List<String> { AssetPickListsValues.EM_PROCESSAMENTO }, (Integer) this.casoReducao?.DiariasAlteradas__c);
            List<Asset> ativosParaAtualizar = new List<Asset>();
    
            for (Asset ativo : ativosList) {
                Asset asset = new Asset();
                asset.Id = ativo.Id;
                asset.Status = contratoPai?.Em_Carencia_Contratual__c ? AssetPickListsValues.INDISPONIVEL : AssetPickListsValues.DISPONIVEL;
                ativosParaAtualizar.add(asset);
            }
    
            assetRepository.atualizar(ativosParaAtualizar);
        }
    }
}