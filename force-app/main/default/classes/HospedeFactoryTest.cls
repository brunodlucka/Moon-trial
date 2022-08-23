@IsTest
public class HospedeFactoryTest {
    @IsTest
    public static void deveCriarHospedeComDadosValidos () {
        HospedeFactory.CriarHospedeInput entradaCriarHospede = new HospedeFactory.CriarHospedeInput();

        entradaCriarHospede.definirTipoComoCrianca();
        entradaCriarHospede.definirQuarto(1);
        entradaCriarHospede.definirIdade(12);
        entradaCriarHospede.definirNomeDoHospede('Pedro Oliveira');
        entradaCriarHospede.definirIdDoResgate('a1b04000000Brx5AAC');

        HospedeFactory hospedeFactory = new HospedeFactory();

        Hospede__c hospede = hospedeFactory.criarHospede(entradaCriarHospede);

        System.assertEquals(1, hospede.Quarto__c);
        System.assertEquals(12, hospede.Idade__c);
        System.assertEquals('Criança', hospede.Tipo__c);
        System.assertEquals('Pedro Oliveira', hospede.Name);
        System.assertEquals('a1b04000000Brx5AAC', hospede.Resgate__c);
    }
}