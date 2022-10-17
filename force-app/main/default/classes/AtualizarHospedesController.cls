public without sharing class AtualizarHospedesController {
    public static final string MSG_SUCESSO = 'Hóspede(s) atualizado(s) com Sucesso';
     @AuraEnabled
    public static String atualizar( String hospedeAEntrarDaReserva,
                                                    List<String> hospedeASairDaReserva,
                                                    String codigoDoHotel,
                                                    String dataDeCheckIn,
                                                    String dataDeCheckOut,
                                                    String numeroDaReserva,
                                                    String numeroDeQuartos,
                                                    Boolean isCommunity) {
        try {
            Id idResgate = pegarIdResgate(numeroDaReserva);
            system.debug(idResgate);
            AlterarReservaOmnibeesUseCase.Entrada entrada = obterEntrada(   hospedeAEntrarDaReserva,
                                                                        hospedeASairDaReserva,
                                                                        codigoDoHotel,
                                                                        dataDeCheckIn,
                                                                        dataDeCheckOut,
                                                                        numeroDaReserva,
                                                                        numeroDeQuartos,
                                                                        idResgate);
            obterUseCase().atualizar(entrada, idResgate, isCommunity);
            return MSG_SUCESSO;
        }catch(Exception ex) {
            new Log().excecao(ex);
            return 'Erro ao atualizar Hóspede(s)';
        }

    }

    private static alterarReservaOmnibeesUseCase.Entrada obterEntrada( 	String hospedeAEntrarDaReserva,
                                                                        List<String> hospedeASairDaReserva,
                                                                        String codigoDoHotel,
                                                                        String dataDeCheckIn,
                                                                        String dataDeCheckOut,
                                                                        String numeroDaReserva,
                                                                        String numeroDeQuartos,
                                                                         Id idResgate) {
        AlterarReservaOmnibeesUseCase.Entrada entrada = new AlterarReservaOmnibeesUseCase.Entrada();

        // Obtem lista de hospedes da reserva
        HospedeRepository hospedeRepository = new HospedeRepository();
        List<Hospede__c> hospedes = hospedeRepository.obterPor(idResgate);

        // Define Hospedes que serão alterados e suas respectivas alterações
        Map<String, String> mapHospedesParaAlterar = definirHospedesAEntrar(hospedeAEntrarDaReserva);

        // Define HospedesOmnibees para cada quarto do resgate
        List<HospedesOmnibees> hospedesOmnibees = gerarHospedesOmnibees(hospedes, integer.valueof(numeroDeQuartos));

        // Define HospedesNomeadosOmnibees do resgate
        HospedesNomeadosOmnibees hospedesNomeadosOmnibees = gerarHospedesNomeadosOmnibees(hospedes);

        // Preenche os dados necessarios da entrada, para alteração de hospedes
        entrada.numeroDaReserva = numeroDaReserva;
        entrada.codigoDoHotel = Integer.valueOf(codigoDoHotel);
        entrada.dataDeCheckIn = date.parse(dataDeCheckIn);
        entrada.dataDeCheckOut = date.parse(dataDeCheckOut);
        entrada.hospedeASairDaReserva = hospedeASairDaReserva;
        entrada.hospedeAEntrarDaReserva = mapHospedesParaAlterar;
        entrada.numeroDoQuarto = numeroDeQuartos;
        entrada.hospedesDosQuartos = hospedesOmnibees;
        entrada.hospedesNomeados = new List<HospedesNomeadosOmnibees>{hospedesNomeadosOmnibees};

        return entrada;
    }

    private static HospedesNomeadosOmnibees gerarHospedesNomeadosOmnibees(List<Hospede__c> hospedes) {
        List<AdultoNomeadoOmnibees> adultoNomeadoOmnibees = new List<AdultoNomeadoOmnibees>();
        List<CriancaNomeadaOmnibees> criancaNomeadaOmnibees = new List<CriancaNomeadaOmnibees>();

        for(Hospede__c hospede : hospedes) {
            if(hospede.Tipo__c == 'Adulto') {
                AdultoNomeadoOmnibees adulto = new AdultoNomeadoOmnibees();
                adulto.definirPrincipal(false);
                adulto.definirNome(hospede.Name);

                adultoNomeadoOmnibees.add(adulto);
            } else {
                CriancaNomeadaOmnibees crianca = new CriancaNomeadaOmnibees();
                crianca.definirIdade(1);
                crianca.definirNome(hospede.Name);

                criancaNomeadaOmnibees.add(crianca);
            }
        }

        HospedesNomeadosOmnibees hospedeNomeado = new HospedesNomeadosOmnibees();
        hospedeNomeado.definirAdultos(adultoNomeadoOmnibees);
        hospedeNomeado.definirCriancas(criancaNomeadaOmnibees);

        return hospedeNomeado;
    }

    private static List<HospedesOmnibees> gerarHospedesOmnibees(List<Hospede__c> hospedes, Integer quantidadeDeQuartos) {
        List<HospedesOmnibees> listaHospedesOmnibees = new List<HospedesOmnibees>();

            HospedesOmnibees hospedeOmnibees = new HospedesOmnibees();
            Integer quantidadeDeAdultos = 0;
            for(Hospede__c hospede : hospedes) {
                if(hospede.Tipo__c == 'Adulto') {
                    quantidadeDeAdultos += 1;
                }

            hospedeOmnibees.definirAdultos(quantidadeDeAdultos);
            hospedeOmnibees.definirCriancas(new List<CriancaOmnibees>());
            listaHospedesOmnibees.add(hospedeOmnibees);
        }

        return listaHospedesOmnibees;
    }

    private static AtualizarHospedesUseCase obterUseCase() {
        AtualizarHospedesUseCase useCaseAlteracao = new AtualizarHospedesUseCase();
        return useCaseAlteracao;
    }

    public static Map<String, String> definirHospedesAEntrar(String input) {
        Map<String, String> novoMap = new Map<String, String>();
        List<Object> result = (List<Object>)JSON.deserializeUntyped(input);

        for(Object obj : result) {
            Map<String,Object> map1 = (Map<String,Object>)obj;
            for(String key : map1.keyset()) {
                novoMap.put(key, (String)map1.get(key));
            }
        }

        return novoMap;
    }

    private static Id pegarIdResgate(String numeroDaReserva) {
        ResgateRepository rp = new ResgateRepository();
        Resgate__c resgate = rp.obterPorNumeroDaReserva(numeroDaReserva);
        System.debug(resgate);
        return resgate.Id;
    }

}