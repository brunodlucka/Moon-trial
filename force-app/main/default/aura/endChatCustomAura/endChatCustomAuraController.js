({
    onAgentTransferConversation: function(cmp, message) {
        var omniAPI = cmp.find("omniToolkit");

        omniAPI.getAgentWorks().then(function(result) {
            var works = JSON.parse(result.works);
            var work = works[0];

            console.log('entrou no getagentworks...');
            console.log(JSON.stringify(works));
            console.log(works);
            
            omniAPI.closeAgentWork({ workId: work.workId }).then(function(res) {
                console.log('entrou no closeAgentWork...');
                console.log(work.workId);

                if (res) {
                    console.log("Trabalho encerrado com sucesso!");
                    $A.enqueueAction(cmp.get('c.verifyWorkIsClosed'));
                } else {
                    console.log("Houve um erro para encerrar o trabalho do agente.");
                }
            }).catch(function(error) {
                console.log(error);
            });
        });          
    },

    verifyWorkIsClosed: function (cmp, event, helper) {
        var omniAPI = cmp.find("omniToolkit");
        console.log('chamou o ouvinte...');

        omniAPI.getAgentWorks().then(function(result) {
            console.log('consulta aos trabalhos em aberto antes de publicar evento no canal...');

            console.log(JSON.stringify(result));
            var works = JSON.parse(result.works);
            console.log(works);

            if (works.length == 0) {
                console.log('nenhum job encontrado...');
                var mc = cmp.find("FecharJanelaChatMessageChannel");
                var payload = { closeTab: 'true' };
                mc.publish(payload);
            } else {
                console.log('job encontrado... enfileirando +1 GET');
                $A.enqueueAction(cmp.get('c.verifyWorkIsClosed'));
            }
        });
    }
})