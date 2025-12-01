/**
 * @Author: Bruno Pereira
 * @Descrição: inicio doprocesso de 
 *             cancelamento de Assinaturas.
 * @Data: 10/03/2022
 */
global class EfetuarCancelamentoAssinaturaController {
	public static final String SUCESSO = 'Sucesso';
	public static final String FALHA = 'Falha';
    
    @InvocableMethod
    public static List<String> iniciar(List<FlowInputs> inputs) {
        Log log = new Log();
        FlowInputs input = inputs.get(0);
        List<String> resultado = new List<String>();

        try {
            List<CancelamentoAssinaturasAbstract.ParametrosProcesso> parametros = input.converterParametrosProcesso();

            if (parametros == null || parametros.size() == 0) { throw new GenericException('Não foi possível converter a lista de assinaturas em parametros de processo de cancelamento.'); }
            if (input.casoCancelamento == null) { throw new GenericException('Não foi possível prosseguir o cancelamento. Caso de cancelamento não informado.'); }
            if (obterIdDaConta(input) == null) { throw new GenericException('Não foi possível obter o ID da conta para realizar o cancelamento.'); }

            new CancelamentoVoluntarioUseCase(parametros, input.casoCancelamento, obterIdDaConta(input), log).iniciar();
            Case casoAtualizar = input.casoCancelamento;
            Boolean anyTrue = input.flags.contains(true);
            Boolean anyFalse = input.flags.contains(false);
            Integer qtdAssinaturasCanceladas = input.calculadoraCancelamentoListModel.size();
            String qtdAssinaturasRevertidas = input.nomeAssinaturasRevertidas ?? '';
            Integer qtdDiariasCanceladas = 0;
            Decimal valorDiariasCanceladas = 0;

            for(CalculadoraCancelamentoModel calc:input.calculadoraCancelamentoListModel){
                qtdDiariasCanceladas += Integer.valueOf(calc.assinatura.SBQQ__Quantity__c);
                valorDiariasCanceladas += calc.assinatura.Valor_liquido_contabil__c;
            }
            

            String result =
                anyTrue && !anyFalse ? 'Não Revertido' :
                anyTrue && anyFalse ? 'Reversão Parcial' :
                'Reversão Total';
            String description = 
                anyTrue && !anyFalse ? 'O cancelamento de plano foi realizado com sucesso.':
                anyTrue && anyFalse ? 'O cancelamento de plano foi revertido parcialmente com sucesso.' :
                'O cancelamento de plano foi revertido com sucesso.';
            casoAtualizar.diariasCanceladas__c = qtdDiariasCanceladas;
            casoAtualizar.Assinaturas_Canceladas__c = String.valueOf(qtdAssinaturasCanceladas); 
            casoAtualizar.ValorLiuquidoAssinaturasCanceladas__c = valorDiariasCanceladas;
            casoAtualizar.Cancelamento_Revertido__c = anyFalse;
            casoAtualizar.Assinaturas_Revertidas__c = qtdAssinaturasRevertidas;
            casoAtualizar.Diarias_Revertidas__c = input.qtdDiariasRevertidas;
            casoAtualizar.ValorLiquidoAssinaturasRevertidas__c = input.valorLiquidoDiariasRevertidas;
            casoAtualizar.Ferramenta_de_Retencao__c = input.listaFerramentasRetencao;
            casoAtualizar.Description = description;
            casoAtualizar.Status = CasePickListsValues.FINALIZADO;
            update casoAtualizar;
            resultado.add(SUCESSO);
        } catch(Exception ex) {
            log.excecaoSemSalvar(ex);
            resultado.add(FALHA);
        } finally {
            log.setContaId(obterIdDaConta(input));
            log.salvar();
        }

        return resultado;
    }

    private static Id obterIdDaConta(FlowInputs input) {
        return input?.calculadoraCancelamentoListModel[0]?.assinatura?.SBQQ__Account__c;
    }

    global class FlowInputs {
        @InvocableVariable
        public List<CalculadoraCancelamentoModel> calculadoraCancelamentoListModel;

        @InvocableVariable
        public Case casoCancelamento;

        @InvocableVariable
        public String motivoCancelamento;

        @InvocableVariable
        public List<Boolean> flags;

        @InvocableVariable
        public String listaFerramentasRetencao;

        @InvocableVariable
        public Integer qtdDiariasRevertidas;

        @InvocableVariable
        public Decimal valorLiquidoDiariasRevertidas;

        @InvocableVariable
        public String nomeAssinaturasRevertidas;

        public List<CancelamentoAssinaturasAbstract.ParametrosProcesso> converterParametrosProcesso() {
            List<CancelamentoAssinaturasAbstract.ParametrosProcesso> parametrosProcessoList = new List<CancelamentoAssinaturasAbstract.ParametrosProcesso>();

            for (CalculadoraCancelamentoModel calcModel : calculadoraCancelamentoListModel) {
                CancelamentoAssinaturasAbstract.ParametrosProcesso parametros = new CancelamentoAssinaturasAbstract.ParametrosProcesso();
                parametros.subscriptionId = calcModel.assinatura.Id;
                parametros.multaNaoCompensatoria = calcModel.multaNaoCompensatoria;
                parametros.valorPago = calcModel.valorPago;
                parametros.motivoCancelamento = motivoCancelamento;
                parametros.saldoFinal = calcModel.saldoFinal;
                parametros.debitosPendentes = calcModel.debitosPendentes;
                parametros.ciclosPagos = calcModel.ciclosPagos;
                parametros.cicloAtual = calcModel.cicloAtual;
                parametros.ciclosTotais = calcModel.totalCiclos;
                parametrosProcessoList.add(parametros);
            }

            return parametrosProcessoList;
        }
    }
}