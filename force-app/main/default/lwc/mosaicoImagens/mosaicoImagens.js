import { LightningElement, api, track } from 'lwc';

export default class MosaicoImagens extends LightningElement {
    @api imagemhotel;
    @api imagensquarto;

    @track indexImagemSelecionada = 0;
    @track imagemSelecionada;
    @track abrirModalImagem = false;

    @api imagens = [
        'https://t-cf.bstatic.com/xdata/images/hotel/max1280x900/175154074.jpg?k=c40e7eb3b81c4f009f16e349ad6808453e255c231157ba11acb5d58d2a9412a8&o=&hp=1',
        'https://t-cf.bstatic.com/xdata/images/hotel/max1280x900/175154423.jpg?k=3727460838d806c09ec539b7869f3912954a9a44d3a9c10b83d665df8ee39eee&o=&hp=1',
        'https://t-cf.bstatic.com/xdata/images/hotel/max1280x900/175154731.jpg?k=11fe6a0f7e5ac800b610abef1980b3a16425cb69cc7aa1d719c6f3ee314fde1f&o=&hp=1',
        'https://t-cf.bstatic.com/xdata/images/hotel/max1280x900/175153144.jpg?k=896879f3a3c2ba89f946d1924b30bc5c8f5c7a852d9991a14dbdaf265e5db92a&o=&hp=1',
        'https://t-cf.bstatic.com/xdata/images/hotel/max1280x900/38675016.jpg?k=bab9298f62a9f170518dbb24521f6c6b0dcfbec46e8eba8e360e81b960dad8c9&o=&hp=1',
        'https://t-cf.bstatic.com/xdata/images/hotel/max1280x900/20876835.jpg?k=54bdfd231da2ecb599fc9f5a7ccbd6259a602616bb4a55d576c6c6e1b3fd19a1&o=&hp=1',
        'https://t-cf.bstatic.com/xdata/images/hotel/max1280x900/20876819.jpg?k=f7173c10e00cacbd4970ad8b4784bced8c4c043abb430ea3877bda276457186d&o=&hp=1',
        'https://t-cf.bstatic.com/xdata/images/hotel/max1280x900/172816238.jpg?k=d0f9dc34db341b17ab533573480a461ba4dd19c94981fe79ab44be662dce213e&o=&hp=1',
    ];

    @api modo;    
    indiceImagemClicada=0;
    modalFechado = true;
    modo1imagem1;
    modo1imagem2;
    modo1imagem3;
    modo1imagem4;
    modo1imagem5;
    modo2imagem1;
    modo2imagem2;
    modo2imagem3;

    renderedCallback(){
        if(this.modo===1){
            this.preencherFotos();
        } else if(this.modo === 2){
            this.preencherFotos();
        }
    }

    get modo1(){
        console.log('imagemquarto modo1' + JSON.stringify(this.imagensquarto));
        return this.modo===1;
    }

    get modo2(){
        //console.log('imagemquarto modo2' + JSON.stringify(this.imagensquarto));
        return this.modo===2;
    }    

    preencherFotos(){
        if(this.imagensquarto && this.imagensquarto.length>4 && this.modo===1){
            this.modo1imagem1 = this.imagensquarto[0];
            this.modo1imagem2 = this.imagensquarto[1];
            this.modo1imagem3 = this.imagensquarto[2];
            this.modo1imagem4 = this.imagensquarto[3];
            this.modo1imagem5 = this.imagensquarto[4];
        } else if(this.imagemhotel && this.imagemhotel.length>2 && this.modo===2){
            this.modo2imagem1 = this.imagemhotel[1];
            this.modo2imagem2 = this.imagemhotel[2];
            this.modo2imagem3 = this.imagemhotel[5];

        }
    }
    get imagensAprimoradas() {

        let imagensFiltradas = this.imagens.filter((imagem,indiceImagem)=>{
            return indiceImagem<5;
        });


        return imagensFiltradas.map((imagem, indiceDaImagem) => {

            return {
                url: imagem,
                indice: indiceDaImagem
            };
        });
    }

    
    fecharModal(){
        this.modalFechado = true;
    }


    abrirModal(event){        
        this.modalFechado = false;
    }

    handleMudarImagem(event) {
        let imagemIndex = event.currentTarget.dataset.id;
        this.indexImagemSelecionada = imagemIndex;
        
    }

    abrirImagem(event) {
        this.imagemSelecionada = this.todasImagens[event.currentTarget.dataset.id];
        this.changeModal();      
    }

    changeModal() {
        this.abrirModalImagem = !this.abrirModalImagem;
    }

    botaoAnteriorFoiClicado() {
        console.log('botaoAnteriorFoiClicado')
        if(!this.todasImagens) {
            return;
        }
        if(this.indexImagemSelecionada == 0) {
            this.indexImagemSelecionada = this.todasImagens.length - 1;
            return;
        }

        this.indexImagemSelecionada = this.indexImagemSelecionada - 1;
    }

    botaoProximoFoiClicado() {
        console.log('botaoProximoFoiClicado')
        if(!this.todasImagens) {
            return;
        }
        if(this.indexImagemSelecionada == this.todasImagens.length - 1) {
            this.indexImagemSelecionada = 0;
            return;
        }
        this.indexImagemSelecionada = this.indexImagemSelecionada + 1;
    }

    botaoAnteriorFoiClicadoModal() {
        let indexImagemAnterior = this.imagemSelecionada.index - 1;
        if(indexImagemAnterior <= 0) {
            indexImagemAnterior = this.todasImagens.length - 1;
        }
        this.imagemSelecionada = this.todasImagens[indexImagemAnterior];
    }

    botaoProximoFoiClicadoModal() {
        let indexProximaImagem = this.imagemSelecionada.index + 1;
        if(indexProximaImagem >= this.todasImagens.length - 1) {
            indexProximaImagem = 0;
        }
        this.imagemSelecionada = this.todasImagens[indexProximaImagem];
    }

    get todasImagens() {
        let imagens = []; 
        let imagensAux;

        if(this.imagemhotel && this.imagemhotel.length > 0) {
            imagensAux = this.imagemhotel;
        }

        if(this.imagensquarto && this.imagensquarto.length > 0) {
            imagensAux = this.imagensquarto;
        }

        if(!imagensAux) {
            console.log('lista vazia')
            return [];
        }

        for(let i = 0; i < imagensAux.length; i++) {
            let imagemUrl = imagensAux[i];
            let imagemSelecionada = i == this.indexImagemSelecionada ? 'slds-carousel__panel' : 'custom-display-none';
            let classe = imagemSelecionada ? 'slds-carousel__indicator-action slds-is-active' : 'slds-carousel__indicator-action';

            imagens.push({
                url: imagemUrl,
                index: i,
                mostrarImagem: imagemSelecionada,
                classe: classe,
                texto: 'Imagem ' + (i + 1)
            })
        }

        return imagens;
    }

    get rotulo(){
        let rotulo;

        if (!this.todasImagens){
            return rotulo;
        }

        rotulo = (this.indexImagemSelecionada+1) + '/' + this.todasImagens.length;

        return rotulo
    }
}