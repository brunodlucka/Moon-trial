import { LightningElement, api, track } from 'lwc';
import lightbox from '@salesforce/resourceUrl/simplelightbox';
import {loadStyle, loadScript} from 'lightning/platformResourceLoader';


export default class MosaicoImagens extends LightningElement {
    @api imagemhotel;
    @api imagensquarto;
    @api modo;
    // TO-DO - Verificar a necessidade de utilizar a variável modo

    @track indexImagemSelecionada = 0;
    @track imagemSelecionada;
    @track abrirModalImagem = false;

    semImagemHotel = 'https://www.viagensmontreal.com/design/sf/sem_imagem_hotel.png';
    semImagemQuarto = 'https://www.viagensmontreal.com/design/sf/sem_imagem_quarto.png';

    // @api imagens = [
    //     'https://t-cf.bstatic.com/xdata/images/hotel/max1280x900/175154074.jpg?k=c40e7eb3b81c4f009f16e349ad6808453e255c231157ba11acb5d58d2a9412a8&o=&hp=1',
    //     'https://t-cf.bstatic.com/xdata/images/hotel/max1280x900/175154423.jpg?k=3727460838d806c09ec539b7869f3912954a9a44d3a9c10b83d665df8ee39eee&o=&hp=1',
    //     'https://t-cf.bstatic.com/xdata/images/hotel/max1280x900/175154731.jpg?k=11fe6a0f7e5ac800b610abef1980b3a16425cb69cc7aa1d719c6f3ee314fde1f&o=&hp=1',
    //     'https://t-cf.bstatic.com/xdata/images/hotel/max1280x900/175153144.jpg?k=896879f3a3c2ba89f946d1924b30bc5c8f5c7a852d9991a14dbdaf265e5db92a&o=&hp=1',
    //     'https://t-cf.bstatic.com/xdata/images/hotel/max1280x900/38675016.jpg?k=bab9298f62a9f170518dbb24521f6c6b0dcfbec46e8eba8e360e81b960dad8c9&o=&hp=1',
    //     'https://t-cf.bstatic.com/xdata/images/hotel/max1280x900/20876835.jpg?k=54bdfd231da2ecb599fc9f5a7ccbd6259a602616bb4a55d576c6c6e1b3fd19a1&o=&hp=1',
    //     'https://t-cf.bstatic.com/xdata/images/hotel/max1280x900/20876819.jpg?k=f7173c10e00cacbd4970ad8b4784bced8c4c043abb430ea3877bda276457186d&o=&hp=1',
    //     'https://t-cf.bstatic.com/xdata/images/hotel/max1280x900/172816238.jpg?k=d0f9dc34db341b17ab533573480a461ba4dd19c94981fe79ab44be662dce213e&o=&hp=1',
    // ];

    indiceImagemClicada=0;

    // modalFechado = true;

    modo1imagem1;
    modo1imagem2;
    modo1imagem3;

    modo2imagem1;
    modo2imagem2;
    modo2imagem3;

    carregouLightbox = false;


    renderedCallback(){
        console.log('Imagens dos quartos >>>> ' + JSON.stringify(this.imagensquarto));
        if(this.modo===1){
            this.preencherFotosDoHotel();
        } else if(this.modo === 2){
            this.preencherFotosDoQuarto();
        }

        this.carregarScript();
    }

    get modo1(){
        return this.modo===1;
    }

    get modo2(){
        return this.modo===2;
    }

    preencherFotosDoHotel() {
        if(this.vazioOuUndefined(this.imagemhotel)) {
            this.hotelSemNenhumaFoto();
            return;
        }

        if(this.imagemhotel.length == 1) {
            this.hotelComApenasUmaFoto();
            return;
        }

        if(this.imagemhotel.length == 2) {
            this.hotelComApenasDuasFotos();
            return;
        }

        if(this.imagemhotel.length >= 3){
            this.hotelComTresOuMaisFotos();
        } 
    }

    vazioOuUndefined(array) {
        return array == undefined || array.length == 0;
    }

    preencherFotosDoQuarto() {
        if(this.vazioOuUndefined(this.imagensquarto)) {
            this.quartoSemNenhumaFoto();
            return;
        }

        if(this.imagensquarto.length == 1) {
            this.quartoComApenasUmaFoto();
            return;
        }

        if(this.imagensquarto.length == 2) {
            this.quartoComApenasDuasFotos();
            return;
        }

        if(this.imagensquarto.length >= 3){
            this.quartoComTresOuMaisFotos();
        }
    }

    hotelSemNenhumaFoto() {
        this.modo1imagem1 = this.semImagemHotel;
        this.modo1imagem2 = this.semImagemHotel;
        this.modo1imagem3 = this.semImagemHotel;
    }

    hotelComApenasUmaFoto() {
        this.modo1imagem1 = this.imagemhotel[0];
        this.modo1imagem2 = this.semImagemHotel;
        this.modo1imagem3 = this.semImagemHotel;
    }

    hotelComApenasDuasFotos() {
        this.modo1imagem1 = this.imagemhotel[0];
        this.modo1imagem2 = this.imagemhotel[1];
        this.modo1imagem3 = this.semImagemHotel;
    }

    hotelComTresOuMaisFotos() {
        this.modo1imagem1 = this.imagemhotel[0];
        this.modo1imagem2 = this.imagemhotel[1];
        this.modo1imagem3 = this.imagemhotel[2];
    }

    quartoSemNenhumaFoto() {
        this.modo2imagem1 = this.semImagemQuarto;
        this.modo2imagem2 = this.semImagemQuarto;
        this.modo2imagem3 = this.semImagemQuarto;
    }

    quartoComApenasUmaFoto() {
        this.modo2imagem1 = this.imagensquarto[0];
        this.modo2imagem2 = this.semImagemQuarto;
        this.modo2imagem3 = this.semImagemQuarto;
    }

    quartoComApenasDuasFotos() {
        this.modo2imagem1 = this.imagensquarto[0];
        this.modo2imagem2 = this.imagensquarto[1];
        this.modo2imagem3 = this.semImagemQuarto;
    }

    quartoComTresOuMaisFotos() {
        this.modo2imagem1 = this.imagensquarto[0];
        this.modo2imagem2 = this.imagensquarto[1];
        this.modo2imagem3 = this.imagensquarto[2];
    }

    carregarScript() {
        if(this.carregouLightbox) {return;}

        Promise.all([
            loadStyle(this, lightbox+'/simplelightbox/simpleLightbox/dist/simpleLightbox.css'),
            loadScript(this, lightbox+'/simplelightbox/simpleLightbox/dist/simpleLightbox.js')
        ])
        .then(() => {
            this.carregouLightbox = true;
        })
        .catch((error) => {
            console.error('erro: ', error);
        })
    }

    abrirModal(event){
        let indice = event.target.dataset.indice;
        let imagens = [];

        if(this.modo1) {
            if(this.vazioOuUndefined(this.imagemhotel)) {
                imagens.push(this.semImagemHotel);
                indice = '0';
            }
            else {
                imagens = this.imagemhotel;
            }
        }
        else {
            if(this.vazioOuUndefined(this.imagensquarto)) {
                imagens.push(this.semImagemQuarto);
                indice = '0';
            }
            else {
                imagens = this.imagensquarto;
            }
        }

        this.abrirLightbox(imagens, parseInt(indice));
    }

    abrirLightbox(imagens, indiceDaPrimeiraImagemAExibir) {
        if(!indiceDaPrimeiraImagemAExibir) {
            indiceDaPrimeiraImagemAExibir = 0;
        }

        SimpleLightbox.open({
            items: imagens,
            startAt : indiceDaPrimeiraImagemAExibir
        });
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

    // abrirImagem(event) {
    //     this.imagemSelecionada = this.todasImagens[event.currentTarget.dataset.id];
    //     this.changeModal();      
    // }

    abrirImagem(event) {
        let indice = event.currentTarget.dataset.id;

        let imagens = [];
        if(this.vazioOuUndefined(this.todasImagens)) {
            if(this.modo1) {
                imagens.push(this.semImagemHotel);
            }
            else {
                imagens.push.semImagemQuarto;
            }
        }
        else {
            this.todasImagens.forEach(element => {
                imagens.push(element.url);
            });
        }

        this.abrirLightbox(imagens, parseInt(indice));
    }

    // changeModal() {
    //     this.abrirModalImagem = !this.abrirModalImagem;
    // }

    botaoAnteriorFoiClicado() {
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
        if(!this.todasImagens) {
            return;
        }
        if(this.indexImagemSelecionada == this.todasImagens.length - 1) {
            this.indexImagemSelecionada = 0;
            return;
        }
        this.indexImagemSelecionada = this.indexImagemSelecionada + 1;
    }

    // botaoAnteriorFoiClicadoModal() {
    //     let indexImagemAnterior = this.imagemSelecionada.index - 1;
    //     if(indexImagemAnterior <= 0) {
    //         indexImagemAnterior = this.todasImagens.length - 1;
    //     }
    //     this.imagemSelecionada = this.todasImagens[indexImagemAnterior];
    // }

    // botaoProximoFoiClicadoModal() {
    //     let indexProximaImagem = this.imagemSelecionada.index + 1;
    //     if(indexProximaImagem >= this.todasImagens.length - 1) {
    //         indexProximaImagem = 0;
    //     }
    //     this.imagemSelecionada = this.todasImagens[indexProximaImagem];
    // }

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