public without sharing class AlterarDataReservaController
{
    @AuraEnabled
    public static SaidaDTO executar(EntradaDTO entrada)
    {
        SaidaDTO saida = new SaidaDTO();
        System.debug('entrada : ' + entrada);

        try{
            // Define HospedesOmnibees para cada quarto do resgate
            List<HospedesOmnibees> hospedesOmnibees = gerarHospedesOmnibees(entrada.hospedes, Integer.valueof(entrada.numeroDoQuarto));

            // Define HospedesNomeadosOmnibees do resgate
            HospedesNomeadosOmnibees hospedesNomeadosOmnibees = gerarHospedesNomeadosOmnibees(entrada.hospedes, entrada.resgate.Conta__r.Name);

            // Preenche os dados necessarios da entrada, para alteração de hospedes
            AlterarReservaOmnibeesUseCase.Entrada entradaUseCase = new AlterarReservaOmnibeesUseCase.Entrada();
            entradaUseCase.alterarDatas = true;
            entradaUseCase.numeroDaReserva = entrada.numeroDaReserva;
            entradaUseCase.codigoDoHotel = entrada.codigoDoHotel;
            entradaUseCase.dataDeCheckIn = entrada.dataDeCheckIn;
            entradaUseCase.dataDeCheckOut = entrada.dataDeCheckOut;
            entradaUseCase.numeroDoQuarto = entrada.numeroDoQuarto;
            entradaUseCase.hospedesDosQuartos = hospedesOmnibees;
            entradaUseCase.hospedesNomeados = new List<HospedesNomeadosOmnibees>{hospedesNomeadosOmnibees};

            AlterarDataReservaUseCase.Entrada entradaData = new AlterarDataReservaUseCase.Entrada();
            entradaData.entradaUseCase = entradaUseCase;
            entradaData.diferencaPontuacao = entrada.diferencaPontuacao;
            entradaData.ativosDevolvidos = entrada.ativosDevolvidos;
            entradaData.mapAssinaturasAtivas = converterAssinaturasAtivas(entrada.listaAssinaturas);

            AlterarDataReservaUseCase alterarData = new AlterarDataReservaUseCase(entrada.resgate);
            saida.converterDa(alterarData.executarAlteracao(entradaData));
        }catch (Exception e) {
            System.debug('Exception : ' + e.getMessage() + ' - ' + e.getStackTraceString());
            new Log().excecao(e);
            saida.msgErro = Label.msgAlterarReservaErroIntegracoes;
        }

        return saida;
    }

    @AuraEnabled
    public static SaidaDTO verificarDisponilidade(EntradaDTO entrada)
    {
        SaidaDTO saida = new SaidaDTO();
        System.debug('entrada : ' + entrada);

        try {
            // Define HospedesOmnibees para cada quarto do resgate
            List<HospedesOmnibees> hospedesOmnibees = gerarHospedesOmnibees(entrada.hospedes, Integer.valueof(entrada.numeroDoQuarto));

            // Define HospedesNomeadosOmnibees do resgate
            HospedesNomeadosOmnibees hospedesNomeadosOmnibees = gerarHospedesNomeadosOmnibees(entrada.hospedes, entrada.resgate.Conta__r.Name);

            // Preenche os dados necessarios da entrada, para alteração de hospedes
            AlterarDataReservaUseCase.Entrada entradaData = new AlterarDataReservaUseCase.Entrada();
            AlterarReservaOmnibeesUseCase.Entrada entradaUseCase = new AlterarReservaOmnibeesUseCase.Entrada();
            entradaUseCase.alterarDatas = true;
            entradaUseCase.numeroDaReserva = entrada.numeroDaReserva;
            entradaUseCase.codigoDoHotel = entrada.codigoDoHotel;
            entradaUseCase.dataDeCheckIn = entrada.dataDeCheckIn;
            entradaUseCase.dataDeCheckOut = entrada.dataDeCheckOut;
            entradaUseCase.numeroDoQuarto = entrada.numeroDoQuarto;
            entradaUseCase.hospedesDosQuartos = hospedesOmnibees;
            entradaUseCase.hospedesNomeados = new List<HospedesNomeadosOmnibees>{hospedesNomeadosOmnibees};
            entradaData.entradaUseCase = entradaUseCase;
            
            AlterarDataReservaUseCase alterarData = new AlterarDataReservaUseCase(entrada.resgate);
            saida.converterDa(alterarData.verificarDisponilidade(entradaData));
        } catch (Exception e) {
            System.debug('Exception : ' + e.getMessage() + ' - ' + e.getStackTraceString());
            new Log().excecao(e);
            saida.msgErro = Label.msgAlterarReservaErroIntegracoes;
        }

        return saida;
    }

    private static HospedesNomeadosOmnibees gerarHospedesNomeadosOmnibees(List<Hospede__c> hospedes, String nomeDaConta)
    {
        List<AdultoNomeadoOmnibees> adultoNomeadoOmnibees = new List<AdultoNomeadoOmnibees>();
        List<CriancaNomeadaOmnibees> criancaNomeadaOmnibees = new List<CriancaNomeadaOmnibees>();

        for(Hospede__c hospede : hospedes) {
            if(hospede.Tipo__c == 'Adulto') {
                AdultoNomeadoOmnibees adulto = new AdultoNomeadoOmnibees();
                adulto.definirPrincipal(false);
                if(hospede.Name == nomeDaConta)
                {
                    adulto.definirPrincipal(true);
                }
                adulto.definirNome(hospede.Name);

                adultoNomeadoOmnibees.add(adulto);
            } else {
                CriancaNomeadaOmnibees crianca = new CriancaNomeadaOmnibees();
                crianca.definirIdade(Integer.valueOf(hospede.Idade__c));
                crianca.definirNome(hospede.Name);

                criancaNomeadaOmnibees.add(crianca);
            }
        }

        HospedesNomeadosOmnibees hospedeNomeado = new HospedesNomeadosOmnibees();
        hospedeNomeado.definirAdultos(adultoNomeadoOmnibees);
        hospedeNomeado.definirCriancas(criancaNomeadaOmnibees);

        return hospedeNomeado;
    }

    private static List<HospedesOmnibees> gerarHospedesOmnibees(List<Hospede__c> hospedes, Integer quantidadeDeQuartos) 
    {
        List<HospedesOmnibees> listaHospedesOmnibees = new List<HospedesOmnibees>();
        
        for (Integer index = 1; index <= quantidadeDeQuartos; index++) {
            	Integer quantidadeDeAdultos = 0;
            	List<Integer> idadeDasCriancas = new List<Integer>();
                HospedesOmnibees hospedeOmnibees = new HospedesOmnibees();
                
            for(Hospede__c hospede : hospedes) {
                // system.debug('hospede: '+hospede);
                if(hospede.Quarto__c == index)
                {
                    if(hospede.Tipo__c == 'Adulto') 
                    {
                        quantidadeDeAdultos += 1;
                    } else if(hospede.Tipo__c == 'Criança') 
                    {
                        idadeDasCriancas.add(hospede.Idade__c.intValue());
                    }
                }
            }
            
            List<CriancaOmnibees> listaCriancasOmnibees = criaListaDeCriancaOmnibees(idadeDasCriancas);
            hospedeOmnibees.definirAdultos(quantidadeDeAdultos);
            hospedeOmnibees.definirCriancas(listaCriancasOmnibees);
            
            listaHospedesOmnibees.add(hospedeOmnibees);
        }

        return listaHospedesOmnibees;
    }

    private static List<CriancaOmnibees> criaListaDeCriancaOmnibees(List<Integer> idadesDasCriancas) {
        List<CriancaOmnibees> listaCriancas = new List<CriancaOmnibees>();

        if (idadesDasCriancas == null) {
            return listaCriancas;
        }

        for (Integer idade : idadesDasCriancas) {
            CriancaOmnibees criancaOmnibees = new CriancaOmnibees();
            criancaOmnibees.definirIdade(idade);

            listaCriancas.add(criancaOmnibees);
        }

        return listaCriancas;
    }

    
    @AuraEnabled
    public static SaidaDTO obterAssinaturasAtivas(String idConta, Datetime checkin) 
    {
        SaidaDTO saida = new SaidaDTO();          
        try {

            Date checkinDate = checkin.date();
            List<SBQQ__Subscription__c> listaAssinaturasAtivas = new SubscriptionRepository().obterPorAccountIdECheckin(idConta, checkinDate);

            saida.converterAssinaturaDTO(listaAssinaturasAtivas);
			System.debug('==== saida'+saida);
            return saida;

        } catch (Exception e) {
            System.debug('Exception : ' + e.getMessage() + ' - ' + e.getStackTraceString());
            new Log().excecao(e);
            saida.msgErro = Label.msgAlterarReservaErroIntegracoes;
        }
        return saida;
    } 

    private static Map<Id,SubscriptionOmnibees> converterAssinaturasAtivas(List<AssinaturaDTO> assinaturaDTO)
    {
        Map<Id,SubscriptionOmnibees> mapAssinaturasAtivas = new Map<Id,SubscriptionOmnibees>();
        system.debug('>>>>>>>>>>>>>>>>>>>>assinaturaDTO: '+assinaturaDTO);
        for(AssinaturaDTO assinaturaAtivaDTO : assinaturaDTO)
        {
            SubscriptionOmnibees assinatura = new SubscriptionOmnibees();
            assinatura.idDaAssinatura       = assinaturaAtivaDTO.id;
            assinatura.nomeAssinatura       = assinaturaAtivaDTO.nomeAssinatura;
            assinatura.diariasSelecionadas  = assinaturaAtivaDTO.diariasSelecionadas;
            assinatura.diariasDisponiveis   = assinaturaAtivaDTO.diariasDisponiveis;

            if(assinatura.diariasSelecionadas > 0)
            {
                mapAssinaturasAtivas.put(assinatura.idDaAssinatura, assinatura);
            }
        }

        return mapAssinaturasAtivas;
    }    

    public class EntradaDTO
    {
        @AuraEnabled public Resgate__c resgate                                  {get; set;}
        @AuraEnabled public Integer codigoDoHotel                               {get; set;}
        @AuraEnabled public Date dataDeCheckIn                                  {get; set;}
        @AuraEnabled public Date dataDeCheckOut                                 {get; set;}
        @AuraEnabled public String numeroDaReserva                              {get; set;}
        @AuraEnabled public String numeroDoQuarto                               {get; set;}
        @AuraEnabled public List<Hospede__c> hospedes                           {get; set;}
        @AuraEnabled public Integer diferencaPontuacao                          {get; set;}
        @AuraEnabled public List<Asset> ativosDevolvidos                        {get; set;}
        @AuraEnabled public List<AssinaturaDTO> listaAssinaturas                {get; set;}
    }

    public class SaidaDTO
    {
        @AuraEnabled public Integer diferencaPontuacao              {get; set;}
        @AuraEnabled public Decimal pontuacao                       {get; set;}
        @AuraEnabled public String msgAlteracao                     {get; set;}
        @AuraEnabled public String msgErro                          {get; set;}
        @AuraEnabled public List<AssinaturaDTO> listaAssinaturas    {get; set;}   
        @AuraEnabled public List<Asset> ativosDevolvidos            {get; set;}   
        
        public SaidaDTO()
        {
            this.listaAssinaturas = new List<AssinaturaDTO>();
        }

        public void converterDa(AlterarDataReservaUseCase.Output resposta) 
        {
            this.msgErro = resposta.msgErro;
            this.diferencaPontuacao = resposta.diferencaPontuacao;
            this.pontuacao = resposta.pontuacao;
            this.msgAlteracao = resposta.msgAlteracao;
            this.ativosDevolvidos = resposta.ativosDevolvidos;
        }

        public void converterAssinaturaDTO(List<SBQQ__Subscription__c> assinaturasAtivas) 
        {

            for (SBQQ__Subscription__c assinatura : assinaturasAtivas) 
            {
                if(assinatura.SBQQ__CoveredAssets__r.isEmpty())
                {
                    continue;
                }
                AssinaturaDTO assinaturaDTO = new AssinaturaDTO();
                assinaturaDTO.nomeAssinatura = assinatura.Name;
                assinaturaDTO.nomeProduto = assinatura.SBQQ__ProductName__c;
                assinaturaDTO.diariasDisponiveis = assinatura.SBQQ__CoveredAssets__r.size(); 
                assinaturaDTO.diariasSelecionadas = 0;
                assinaturaDTO.dataInicial = assinatura.SBQQ__StartDate__c.format();
                assinaturaDTO.dataFinal = assinatura.SBQQ__EndDate__c.format();
                assinaturaDTO.pontosEquivalentes = Integer.valueOf(assinatura.SBQQ__Product__r.Pontos_Omnibees__c);
                assinaturaDTO.pontosEquivalentesPorAssinatura = 0;
                assinaturaDTO.Id = assinatura.Id;
                assinaturaDTO.idBotaoSomar = assinaturaDTO.Id+'idBotaoSomar';
                assinaturaDTO.idBotaoDiminuir = assinaturaDTO.Id+'idBotaoDiminuir';

                this.listaAssinaturas.add(assinaturaDTO);
            }
        }
        
    }

    public class AssinaturaDTO 
    {
        @AuraEnabled public String id {get; set;}
        @AuraEnabled public String nomeAssinatura {get; set;}
        @AuraEnabled public String nomeProduto {get; set;}
        @AuraEnabled public Integer diariasDisponiveis {get; set;}
        @AuraEnabled public Integer diariasSelecionadas {get; set;}
        @AuraEnabled public String dataInicial {get; set;}
        @AuraEnabled public String dataFinal {get; set;}
        @AuraEnabled public Integer pontosEquivalentes {get; set;}
        @AuraEnabled public Integer pontosEquivalentesPorAssinatura {get; set;}
        @AuraEnabled public String idBotaoSomar {get; set;}
        @AuraEnabled public String idBotaoDiminuir {get; set;}
    } 
}