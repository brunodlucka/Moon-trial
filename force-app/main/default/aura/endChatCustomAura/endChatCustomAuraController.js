({
    doInit: function(cmp) {
        var workIdClosed = cmp.get("v.workIdClosed");
        console.log('entrou no aura...');
        console.log(workIdClosed);

        if (workIdClosed != null) {
            var omniAPI = cmp.find("omniToolkit");
            
            omniAPI.getAgentWorks().then(function(result) {
                console.log('verificando works...');

                console.log(JSON.stringify(result));
                var works = JSON.parse(result.works);
                console.log(works);
    
                if (works.length == 0) {
                    console.log('nenhum job encontrado...');
                    var mc = cmp.find("FecharJanelaChatMessageChannel");
                    var payload = { closeTab: 'true' };
                    mc.publish(payload);
                }
            });
        }
    },

    onAgentSend: function(cmp, evt, helper) {
        var conversationKit = cmp.find("conversationKit");

        var recordId = evt.getParam("recordId");
        var content = evt.getParam("content");

        if (content.includes('Por favor, poderia avaliar o meu atendimento?') && content.includes('Montreal')) {
            conversationKit.endChat({
                recordId: recordId
            }).then(function(result) {
                if (result) {
                    console.log("Chat encerrado com sucesso!");
                }
            }).catch(error => {
                console.log('Ocorreu um erro no encerramento do chat');
                console.log(error);
            });
        }
    },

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
                    cmp.set("v.workIdClosed", work.workId);
                } else {
                    console.log("Houve um erro para encerrar o trabalho do agente.");
                }
            }).catch(function(error) {
                console.log(error);
            });
        });          
    },

    handleWorkIdClosed : function (cmp, event, helper) {
        console.log('entrou no handleWorkIdClosed...');
        console.log(event.getParam("value"));

        var omniAPI = cmp.find("omniToolkit");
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
            }
        });
    }
})