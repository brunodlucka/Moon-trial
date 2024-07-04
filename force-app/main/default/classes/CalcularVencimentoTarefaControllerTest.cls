@isTest
public class CalcularVencimentoTarefaControllerTest {

    @isTest
    static void testCalculaDataHoraVencimento_Manha() {
        // Teste para horário da manhã (< 12h)
        CalcularVencimentoTarefaController.dataHoraVencimentoAuxiliar = DateTime.newInstance(2023, 6, 28, 10, 0, 0);
        List<CalcularVencimentoTarefaController.FlowOutputs> result = CalcularVencimentoTarefaController.calculaDataHoraVencimento();
        
        System.assertEquals(1, result.size());
        System.assertEquals(DateTime.newInstance(2023, 6, 28, 14, 30, 0), result[0].dataHoraVencimento);
        System.assertEquals(DateTime.newInstance(2023, 6, 28, 14, 0, 0), result[0].dataHoraLembretes);
    }

    @isTest
    static void testCalculaDataHoraVencimento_Tarde() {
        // Teste para horário da tarde (>= 12h e <= 15h)
        CalcularVencimentoTarefaController.dataHoraVencimentoAuxiliar = DateTime.newInstance(2023, 6, 28, 14, 0, 0);
        List<CalcularVencimentoTarefaController.FlowOutputs> result = CalcularVencimentoTarefaController.calculaDataHoraVencimento();
        
        System.assertEquals(1, result.size());
        System.assertEquals(DateTime.newInstance(2023, 6, 29, 14, 0, 0), result[0].dataHoraVencimento);
        System.assertEquals(DateTime.newInstance(2023, 6, 29, 13, 30, 0), result[0].dataHoraLembretes);
    }

    @isTest
    static void testCalculaDataHoraVencimento_Noite() {
        // Teste para horário da noite (> 15h)
        CalcularVencimentoTarefaController.dataHoraVencimentoAuxiliar = DateTime.newInstance(2023, 6, 28, 16, 0, 0);
        List<CalcularVencimentoTarefaController.FlowOutputs> result = CalcularVencimentoTarefaController.calculaDataHoraVencimento();
        
        System.assertEquals(1, result.size());
        System.assertEquals(DateTime.newInstance(2023, 6, 29, 15, 30, 0), result[0].dataHoraVencimento);
        System.assertEquals(DateTime.newInstance(2023, 6, 29, 15, 0, 0), result[0].dataHoraLembretes);
    }

    @isTest
    static void testCalculaDataHoraVencimento_Sexta() {
        // Teste para sexta-feira
        CalcularVencimentoTarefaController.dataHoraVencimentoAuxiliar = DateTime.newInstance(2023, 6, 30, 10, 0, 0); // Sexta-feira
        List<CalcularVencimentoTarefaController.FlowOutputs> result = CalcularVencimentoTarefaController.calculaDataHoraVencimento();
        
        System.assertEquals(1, result.size());
        System.assertEquals(DateTime.newInstance(2023, 6, 30, 14, 30, 0), result[0].dataHoraVencimento); // Sexta-feira
        System.assertEquals(DateTime.newInstance(2023, 6, 30, 14, 0, 0), result[0].dataHoraLembretes);
    }

    @isTest
    static void testCalculaDataHoraVencimento_Sabado() {
        // Teste para sábado, verificando se a data de vencimento cai no fim de semana
        CalcularVencimentoTarefaController.dataHoraVencimentoAuxiliar = DateTime.newInstance(2023, 7, 1, 10, 0, 0); // Sábado
        List<CalcularVencimentoTarefaController.FlowOutputs> result = CalcularVencimentoTarefaController.calculaDataHoraVencimento();
        
        System.assertEquals(1, result.size());
        System.assertEquals(DateTime.newInstance(2023, 7, 3, 14, 30, 0), result[0].dataHoraVencimento); // Segunda-feira
        System.assertEquals(DateTime.newInstance(2023, 7, 3, 14, 0, 0), result[0].dataHoraLembretes);
    }

    @isTest
    static void testCalculaDataHoraVencimento_Domingo() {
        // Teste para domingo, verificando se a data de vencimento cai no fim de semana
        CalcularVencimentoTarefaController.dataHoraVencimentoAuxiliar = DateTime.newInstance(2023, 7, 2, 10, 0, 0); // Domingo
        List<CalcularVencimentoTarefaController.FlowOutputs> result = CalcularVencimentoTarefaController.calculaDataHoraVencimento();
        
        System.assertEquals(1, result.size());
        System.assertEquals(DateTime.newInstance(2023, 7, 3, 14, 30, 0), result[0].dataHoraVencimento); // Segunda-feira
        System.assertEquals(DateTime.newInstance(2023, 7, 3, 14, 0, 0), result[0].dataHoraLembretes);
    }
}