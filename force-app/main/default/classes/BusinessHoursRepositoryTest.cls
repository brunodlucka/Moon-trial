@isTest
public class BusinessHoursRepositoryTest {
    
    @isTest
    public static void obterPeloNomeTest() {
        BusinessHours bh = new BusinessHoursRepository().obterPorNome('Chatbot');
        System.assert(bh != null, 'Deveria ser diferente de nulo');
    }

    @isTest
    public static void retornoNulo() {
        BusinessHours bh = new BusinessHoursRepository().obterPorNome('HorarioComercialInexistente');
        System.assert(bh == null, 'Deveria ser nulo');
    }
}