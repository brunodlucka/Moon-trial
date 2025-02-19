trigger ChatterPostParaUsuarioConvidado on ChatterPostParaUsuarioConvidado__e (after insert) {
    new AgregarInformacoesDeCobrancaUseCase().inserirPostagemDoChatter(Trigger.new);
}