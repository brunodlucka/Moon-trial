public without sharing class AtualizarHospedesController {
    public class Entrada {
        public String nomesAlterados {get; set;}
        public String codigoDoHotel {get; set;}
        public String dataDeCheckIn {get; set;}
        public String dataDeCheckOut {get; set;}
        public String numeroDaReserva {get; set;}
        public String numeroDeQuartos {get; set;}
        public Boolean isCommunity {get; set;}
    }

     @AuraEnabled
    public static String atualizar( String hospedeAEntrarDaReserva,
                                                    List<String> hospedeASairDaReserva,
                                                    String codigoDoHotel,
                                                    String dataDeCheckIn,
                                                    String dataDeCheckOut,
                                                    String numeroDaReserva,
                                                    String numeroDeQuartos,
                                                    Boolean isCommunity) {

            Id idResgate = pegarIdResgate(numeroDaReserva);
            AtualizarHospedesUseCase.Entrada entrada = obterEntrada(hospedeAEntrarDaReserva,
                                                                        hospedeASairDaReserva,
                                                                        codigoDoHotel,
                                                                        dataDeCheckIn,
                                                                        dataDeCheckOut,
                                                                        numeroDaReserva,
                                                                        numeroDeQuartos,
                                                                        idResgate,
                                                                        isCommunity);

            return new AtualizarHospedesUseCase(entrada).atualizar();
    }

    private static AtualizarHospedesUseCase.Entrada obterEntrada( String hospedeAEntrarDaReserva,
                                                                        List<String> hospedeASairDaReserva,
                                                                        String codigoDoHotel,
                                                                        String dataDeCheckIn,
                                                                        String dataDeCheckOut,
                                                                        String numeroDaReserva,
                                                                        String numeroDeQuartos,
                                                                        Id idResgate,
                                                                        Boolean isCommunity) {
        AtualizarHospedesUseCase.Entrada entrada = new AtualizarHospedesUseCase.Entrada();

        // Obtem lista de hospedes da reserva
        HospedeRepository hospedeRepository = new HospedeRepository();
        List<Hospede__c> hospedes = hospedeRepository.obterPor(idResgate);

        // Define Hospedes que serão alterados e suas respectivas alterações
        Map<String, String> nomesAlteradosMap = definirHospedesAEntrar(hospedeAEntrarDaReserva);

        // Define HospedesOmnibees para cada quarto do resgate
        List<HospedesOmnibees> hospedesOmnibees = gerarHospedesOmnibees(hospedes, integer.valueof(numeroDeQuartos));

        // Define HospedesNomeadosOmnibees do resgate
        HospedesNomeadosOmnibees hospedesNomeadosOmnibees = gerarHospedesNomeadosOmnibees(hospedes, nomesAlteradosMap);

        // Preenche os dados necessarios da entrada, para alteração de hospedes
        entrada.numeroDaReserva = numeroDaReserva;
        entrada.codigoDoHotel = Integer.valueOf(codigoDoHotel);
        entrada.dataDeCheckIn = date.parse(dataDeCheckIn);
        entrada.dataDeCheckOut = date.parse(dataDeCheckOut);
        entrada.nomesAlterados = nomesAlteradosMap;
        entrada.numeroDoQuarto = numeroDeQuartos;
        entrada.hospedesDosQuartos = hospedesOmnibees;
        entrada.idResgate = idResgate;
        entrada.isCommunity = isCommunity;
        entrada.hospedesNomeados = new List<HospedesNomeadosOmnibees>{hospedesNomeadosOmnibees};

        return entrada;
    }

    private static HospedesNomeadosOmnibees gerarHospedesNomeadosOmnibees(List<Hospede__c> hospedes, Map<String, String> nomesAlteradosMap) {
        List<AdultoNomeadoOmnibees> adultoNomeadoOmnibees = new List<AdultoNomeadoOmnibees>();
        List<CriancaNomeadaOmnibees> criancaNomeadaOmnibees = new List<CriancaNomeadaOmnibees>();
        Boolean principal = true;
        for(Hospede__c hospede : hospedes) {
            string novoNome = nomesAlteradosMap.containsKey(hospede.Name) ? nomesAlteradosMap.get(hospede.Name) : hospede.Name;
            if(hospede.Tipo__c == HospedePickListsValues.ADULTO) {
                AdultoNomeadoOmnibees adulto = new AdultoNomeadoOmnibees();
                adulto.definirPrincipal(principal);
                principal = false;
                adulto.definirNome(novoNome);

                adultoNomeadoOmnibees.add(adulto);
            } else {
                CriancaNomeadaOmnibees crianca = new CriancaNomeadaOmnibees();
                crianca.definirIdade(hospede.Idade__c?.intValue());
                crianca.definirNome(novoNome);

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

        for(Integer quarto = 1; quarto <= quantidadeDeQuartos; quarto ++) {
            HospedesOmnibees hospedeOmnibees = new HospedesOmnibees();
            List<CriancaOmnibees> criancas = new List<CriancaOmnibees>();
            Integer quantidadeHospedeAdultos = 0;

            for(Hospede__c hospede : hospedes) {
                if(hospede.Quarto__c == quarto) {
                    if(hospede.Tipo__c == HospedePickListsValues.ADULTO) {
                        quantidadeHospedeAdultos += 1;
                    }else{
                        CriancaOmnibees crianca = new CriancaOmnibees();
                        crianca.definirIdade(hospede.Idade__c.intValue());
                        criancas.add(crianca);
                    }
                }
            }
            hospedeOmnibees.definirAdultos(quantidadeHospedeAdultos);

            hospedeOmnibees.definirCriancas(criancas);

            listaHospedesOmnibees.add(hospedeOmnibees);
        }
        return listaHospedesOmnibees;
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