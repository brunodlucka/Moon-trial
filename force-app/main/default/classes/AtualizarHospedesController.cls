public without sharing class AtualizarHospedesController {
    public class Entrada {
        @AuraEnabled public String nomesAlterados {get; set;}
        @AuraEnabled public String codigoDoHotel {get; set;}
        @AuraEnabled public String dataDeCheckIn {get; set;}
        @AuraEnabled public String dataDeCheckOut {get; set;}
        @AuraEnabled public String numeroDaReserva {get; set;}
        @AuraEnabled public String numeroDeQuartos {get; set;}
        @AuraEnabled public Boolean isCommunity {get; set;}
        @AuraEnabled public Id idResgate {get; set;}
<<<<<<< HEAD
        @AuraEnabled public Date dataCancelamentoGratis  {get; set;}
=======
>>>>>>> 31aab542f05467d4304fd6b9ed6dfc35ecc10e65
    }

    @AuraEnabled
    public static String atualizar(Entrada entrada) {
            entrada.idResgate = pegarIdResgate(entrada.numeroDaReserva);
            AtualizarHospedesUseCase.Entrada entradaUseCase = obterEntradaUseCase(entrada);
            return new AtualizarHospedesUseCase(entradaUseCase).atualizar();
    }

    private static AtualizarHospedesUseCase.Entrada obterEntradaUseCase(Entrada entrada) {
        AtualizarHospedesUseCase.Entrada entradaUseCase = new AtualizarHospedesUseCase.Entrada();

        HospedeRepository hospedeRepository = new HospedeRepository();
        List<Hospede__c> hospedes = hospedeRepository.obterPor(entrada.idResgate);

        Map<String, String> nomesAlteradosMap = definirHospedesAEntrar(entrada.nomesAlterados);

        List<HospedesOmnibees> hospedesOmnibees = gerarHospedesOmnibees(hospedes, integer.valueof(entrada.numeroDeQuartos));

        HospedesNomeadosOmnibees hospedesNomeadosOmnibees = gerarHospedesNomeadosOmnibees(hospedes, nomesAlteradosMap);

        entradaUseCase.numeroDaReserva = entrada.numeroDaReserva;
        entradaUseCase.codigoDoHotel = Integer.valueOf(entrada.codigoDoHotel);
        entradaUseCase.dataDeCheckIn = date.parse(entrada.dataDeCheckIn);
        entradaUseCase.dataDeCheckOut = date.parse(entrada.dataDeCheckOut);
        entradaUseCase.nomesAlterados = nomesAlteradosMap;
        entradaUseCase.numeroDoQuarto = entrada.numeroDeQuartos;
        entradaUseCase.hospedesDosQuartos = hospedesOmnibees;
        entradaUseCase.idResgate = entrada.idResgate;
        entradaUseCase.isCommunity = entrada.isCommunity;
<<<<<<< HEAD
        entradaUseCase.dataCancelamentoGratis = entrada.dataCancelamentoGratis;
=======
>>>>>>> 31aab542f05467d4304fd6b9ed6dfc35ecc10e65
        entradaUseCase.hospedesNomeados = new List<HospedesNomeadosOmnibees>{hospedesNomeadosOmnibees};
        return entradaUseCase;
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

    public static Map<String, String> definirHospedesAEntrar(String nomesAlterados) {
        Map<String, String> novoMap = new Map<String, String>();
        List<Object> result = (List<Object>)JSON.deserializeUntyped(nomesAlterados);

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