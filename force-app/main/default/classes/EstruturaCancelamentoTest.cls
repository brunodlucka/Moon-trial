/**
 * @Author: Bruno Pereira
 * @Descrição: Estrutura de Cancelamento de Assinaturas
 * @Data: 14/03/2022
 */

@isTest
public class EstruturaCancelamentoTest {
    @isTest
    static void converterPara_SemMultaAberta_Sucesso_Test() {
        List<EstruturaCancelamento> lista = new List<EstruturaCancelamento>();
        
        EstruturaCancelamento estrutura = new EstruturaCancelamento();
    	estrutura.subscriptionId = 'a1B04000000EYxyEAG';
    	estrutura.casoId = '50004000008KwlxAAC';
    	estrutura.diariasUtilizadas = 3;
        estrutura.multaNaoCompensatoria = 80.0;
        estrutura.multaPermanenciaMinima = 80.0;
        estrutura.valorPago = 125.0;
        estrutura.motivoCancelamento = 'Indisponibilidade de hotéis';
        estrutura.saldoFinal = 200.00;
        estrutura.numAssinaturasAtivas = 1;
        estrutura.debitosPendentes = 180.0;
        estrutura.multaAdesao = 600/12 * 7;
        estrutura.idsMultasEmAberto = null;
        estrutura.tipoCancelamento = 'Parcial';
        
        Test.startTest();
        EfetuarCancelamentoAssinaturaUseCase.ParametrosProcesso parametros = new EfetuarCancelamentoAssinaturaUseCase.ParametrosProcesso();
        System.debug('sapora1>' + estrutura);
        
        parametros = estrutura.converterPara();
        Test.stopTest();
        
        System.debug('Sapora >' + parametros);
        System.assert(parametros != null);
    }
    
    @isTest
    static void converterPara_ComMultaAberta_Sucesso_Test() {
        List<EstruturaCancelamento> lista = new List<EstruturaCancelamento>();
        List<String>multas = new List<String>();
        multas.add('@56.12');
        
        EstruturaCancelamento estrutura = new EstruturaCancelamento();
    	estrutura.subscriptionId = 'a1B04000000EYxyEAG';
    	estrutura.casoId = '50004000008KwlxAAC';
    	estrutura.diariasUtilizadas = 3;
        estrutura.multaNaoCompensatoria = 80.0;
        estrutura.multaPermanenciaMinima = 80.0;
        estrutura.valorPago = 125.0;
        estrutura.motivoCancelamento = 'Indisponibilidade de hotéis';
        estrutura.saldoFinal = 200.00;
        estrutura.numAssinaturasAtivas = 1;
        estrutura.debitosPendentes = 180.0;
        estrutura.multaAdesao = 600/12 * 7;
        estrutura.idsMultasEmAberto = multas;
		estrutura.tipoCancelamento = 'Parcial';
        
        Test.startTest();
        	EfetuarCancelamentoAssinaturaUseCase.ParametrosProcesso parametros = estrutura.converterPara();
        Test.stopTest();
        
        System.assert(parametros != null);
    }	
}