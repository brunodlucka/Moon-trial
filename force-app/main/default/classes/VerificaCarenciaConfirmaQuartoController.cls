public without sharing class VerificaCarenciaConfirmaQuartoController 
{
    @AuraEnabled
    public static Carencia emCarencia(EntradaDTO entrada) 
    {
        try{
            System.debug('ENTRADA' + entrada);
            entrada.idDaConta = obterIdDaConta(entrada.idDoCaso);
            VerificaCarenciaConfirmaQuartoUseCase verificaCarenciaUseCase = new VerificaCarenciaConfirmaQuartoUseCase();
            Boolean emCarencia = verificaCarenciaUseCase.estaEmCarencia(entrada);
            return new Carencia(emCarencia);
        }catch(Exception ex) {
            return new Carencia().ocorreuErro(ex);
        }
    }

    private static Id obterIdDaConta(Id casoId) 
    {
        if(casoId == null)
        {
            return new UserRepository().obterUsuarioLogado().AccountId;
        }

        return new CaseRepository().obterPorId(casoId).AccountId;
    }

    public class Carencia 
    {
        @AuraEnabled public String status      {get; set;}
        @AuraEnabled public String msgErro     {get; set;}
        @AuraEnabled public Boolean emCarencia {get; set;}

        private Carencia() 
        {
            this.emCarencia = false;
            this.status = '';
            this.msgErro = '';
        }

        private Carencia(Boolean emCarencia) 
        {
            this.emCarencia = emCarencia;
        }

        private Carencia ocorreuErro(Exception ex) 
        {
            this.Status = 'ERRO';
            if(ex.getMessage().contains(Label.msgQuantidadeDeQuartosSelecionadosSuperior) || 
                ex.getMessage().contains(Label.msgQuantidadeDeQuartosSelecionadosInferior) ||
                ex.getMessage().contains(Label.msgQuantidadeDeHospedesDiferenteDaPesquisada))
            {
                this.msgErro = ex.getMessage();
            }else
            {
                this.emCarencia = true;
                new Log().excecao(ex);
            }          
            return this;
        }
    }
    public class EntradaDTO 
    {
        @AuraEnabled public Id idDoCaso                                  {get; set;}
        @AuraEnabled public Id idDaConta                                 {get; set;}
        @AuraEnabled public Date dataDeCheckIn                           {get; set;}
        @AuraEnabled public Integer quantidadeDeQuartos                  {get; set;}
        @AuraEnabled public List<HospedesDTO> hospedesDosQuartos         {get; set;}
        @AuraEnabled public List<QuartosEscolhidosDTO> quartosSelecionados   {get; set;}
    }

    public class HospedesDTO 
    {
        @AuraEnabled public Integer adultos {get; set;}
        @AuraEnabled public List<CriancaDTO> criancas {get; set;}

    }

    public class QuartosEscolhidosDTO
    {
        //@AuraEnabled public String RoomName {get; set;}
        @AuraEnabled public List<TarifasDTO> tarifas {get; set;}
    }

    public class TarifasDTO 
    {
        @AuraEnabled public Integer Adultos {get; set;}
        @AuraEnabled public Integer Criancas {get; set;}
    }

    public class CriancaDTO 
    {
        @AuraEnabled public Integer idade {get; set;}
    }

    // public class QuartosEscolhidosDTO 
    // {
    //     @AuraEnabled public Integer idDoQuarto {get; set;}
    //     @AuraEnabled public Integer idDaTarifa {get; set;}
    //     @AuraEnabled public Integer quantidade {get; set;}
    // }
}