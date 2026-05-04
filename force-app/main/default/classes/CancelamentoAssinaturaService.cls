public class CancelamentoAssinaturaService {

    public class Request {
        @InvocableVariable(required = true)
        public List<CalculadoraCancelamentoModel> itens;

        @InvocableVariable(required = true)
        public List<Boolean> flags;

        @InvocableVariable
        public Boolean isentarMultaNaoCompensatoria;
    }

    public class Response {
        @InvocableVariable
        public List<CalculadoraCancelamentoModel> itensFiltrados;

        /* Valores de assinaturas revertidas */
        @InvocableVariable
        public Integer quantidadeAssinaturasRevertidas = 0;

        @InvocableVariable
        public Decimal valorLiquidoAssinaturasRevertidas = 0;

        @InvocableVariable
        public String nomeAssinaturasRevertidas;

        @InvocableVariable
        public String nomeAssinaturasSelecionadas;

        /* Valores da Calculadora */
        @InvocableVariable
        public Decimal debitosPendentesTotal;
        
        @InvocableVariable
        public String mensagemDeErro;
        
        @InvocableVariable
        public Decimal multaNaoCompensatoriaTotal;
        
        @InvocableVariable
        public Decimal saldoFinalTotal;
        
        @InvocableVariable
        public Decimal valorDiariasUtilizadasTotal;
        
        @InvocableVariable
        public Decimal valorPagoTotal;
    }

    @InvocableMethod(label='Filtrar CalculadoraCancelamentoModel')
    public static List<Response> filtrar(List<Request> requests) {

        Request req = requests[0];
        Response resp = new Response();
        resp.itensFiltrados = new List<CalculadoraCancelamentoModel>();

        CalculadoraCancelamentoController.FlowInputs[] inputsToCalc = new List<CalculadoraCancelamentoController.FlowInputs>();
        CalculadoraCancelamentoController.FlowInputs inpt = new CalculadoraCancelamentoController.FlowInputs();
        inpt.isentarMultaNaoCompensatoria = req.isentarMultaNaoCompensatoria;
        inputsToCalc.add(inpt);


        if (req.itens.size() != req.flags.size()) {
            throw new AuraHandledException('A lista de itens e a lista de booleanos devem ter o mesmo tamanho.');
        }
        String[] nomeAssinaturasRevertidas = new List<String>();
        String[] nomeAssinaturasSelecionadas = new List<String>();

        for (Integer i = 0; i < req.itens.size(); i++) {
            if (req.flags[i]) {
                resp.itensFiltrados.add(req.itens[i]);
                nomeAssinaturasSelecionadas.add(req.itens[i].assinatura.Name);
            }else{
                nomeAssinaturasRevertidas.add(req.itens[i].assinatura.Name);
                resp.quantidadeAssinaturasRevertidas += Integer.valueOf(req.itens[i].assinatura.SBQQ__Quantity__c);
                resp.valorLiquidoAssinaturasRevertidas += req.itens[i].assinatura.Valor_liquido_contabil__c;
            }
        }

        inputsToCalc[0].calculadoraCancelamentoListModel = resp.itensFiltrados;
        resp.nomeAssinaturasRevertidas = joinWithE(nomeAssinaturasRevertidas) ?? 'Nenhum';
        resp.nomeAssinaturasSelecionadas = joinWithE(nomeAssinaturasSelecionadas)?? 'Nenhum';

        if(inputsToCalc[0].calculadoraCancelamentoListModel.size() != 0) {
            CalculadoraCancelamentoController.FlowOutputs output = CalculadoraCancelamentoController.calcular(inputsToCalc)[0];
            resp.debitosPendentesTotal = output.debitosPendentesTotal;
            resp.mensagemDeErro = output.mensagemDeErro;
            resp.multaNaoCompensatoriaTotal = output.multaNaoCompensatoriaTotal;
            resp.saldoFinalTotal = output.saldoFinalTotal;
            resp.valorDiariasUtilizadasTotal = output.valorDiariasUtilizadasTotal;
            resp.valorPagoTotal = output.valorPagoTotal;
        } else {
            resp.debitosPendentesTotal = 0;
            resp.mensagemDeErro = '';
            resp.multaNaoCompensatoriaTotal = 0;
            resp.saldoFinalTotal = 0;
            resp.valorDiariasUtilizadasTotal = 0;
            resp.valorPagoTotal = 0;
        }
        return new List<Response>{ resp };
    }

    public static String joinWithE(List<String> itens) {
        if (itens == null || itens.isEmpty()) {
            return null;
        }
        if (itens.size() == 1) {
            return itens[0];
        }
        if (itens.size() == 2) {
            return itens[0] + ' e ' + itens[1];
        }

        List<String> copia = new List<String>(itens);
        String ultimo = copia.remove(copia.size() - 1);
        return String.join(copia, ', ') + ' e ' + ultimo;
    }
<<<<<<< HEAD
}
=======
}
>>>>>>> 31aab542f05467d4304fd6b9ed6dfc35ecc10e65
