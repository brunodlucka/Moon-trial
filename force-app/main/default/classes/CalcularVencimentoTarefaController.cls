/**
 * Classe acionada pelo Flow "Tarefa - Subflow - Orquestrador de Tarefas",
 * utilizada para calcular a Data e Hora de Vencimento das Tarefas criadas no Lead e Oportunidade
 * Autor: Otavio Passarelli
 * Data: 02/07/2024
 */
global class CalcularVencimentoTarefaController {
    
    public static DateTime dataHoraVencimentoAuxiliar;

    @InvocableMethod
    public static List<FlowOutputs> calculaDataHoraVencimento() {
        FlowOutputs flowOutput = new FlowOutputs();
        List<FlowOutputs> listaFlowOutputs = new List<FlowOutputs>();
        DateTime dataHoraVencimento = dataHoraVencimentoAuxiliar != null ? dataHoraVencimentoAuxiliar : System.now();

        if(dataHoraVencimento.hour() < 12) {
            dataHoraVencimento = DateTime.newInstance(dataHoraVencimento.year(), dataHoraVencimento.month(), dataHoraVencimento.day(), 14, 30, 0);

        } else if(dataHoraVencimento.hour() >= 12 && dataHoraVencimento.hour() <= 15) {
            dataHoraVencimento = dataHoraVencimento.addDays(1);

        } else if(dataHoraVencimento.hour() > 15) {
            dataHoraVencimento = dataHoraVencimento.addDays(1);
            dataHoraVencimento = DateTime.newInstance(dataHoraVencimento.year(), dataHoraVencimento.month(), dataHoraVencimento.day(), 15, 30, 0);
        }

        String diaDaSemana = dataHoraVencimento.format('u');
        if(diaDaSemana == '6') {
            dataHoraVencimento = dataHoraVencimento.addDays(2);
        } else if(diaDaSemana == '7') {
            dataHoraVencimento = dataHoraVencimento.addDays(1);
        }
        
        DateTime dataHoraLembretes = dataHoraVencimento.addMinutes(-30);

        try{    
            flowOutput.dataHoraVencimento = dataHoraVencimento;
            flowOutput.dataHoraLembretes = dataHoraLembretes;
            listaFlowOutputs.add(flowOutput);

        } catch (Exception e) {
            new Log().excecao(e);
        }

        return listaFlowOutputs;
    }

    public class FlowOutputs {
        @InvocableVariable (label = 'Valores Data Hora Vencimento')
        public DateTime dataHoraVencimento;

        @InvocableVariable (label = 'Valores Data Hora Lembretes')
        public DateTime dataHoraLembretes;
    }
}