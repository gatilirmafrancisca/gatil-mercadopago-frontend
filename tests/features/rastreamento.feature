# language: pt
Funcionalidade: Google Tag Manager no site inteiro (Consent Mode básico)

  Cenário: Sem aceite, o GTM não é carregado em nenhuma página
    Dado que ainda não escolhi nada no aviso de cookies
    Quando eu acesso "/regulamento-acao"
    Então devo ver o aviso de cookies
    E o GTM não deve ter sido carregado

  Cenário: Ao aceitar fora da página de doação, o GTM carrega e registra cada página
    Dado que ainda não escolhi nada no aviso de cookies
    Quando eu acesso "/regulamento-acao"
    E aceito os cookies
    Então o GTM deve ter sido carregado uma vez
    E o consentimento enviado ao GTM deve liberar estatísticos e marketing
    E o dataLayer deve ter 1 page_view_spa de "/regulamento-acao"
    Quando navego pelo link "Política de Privacidade"
    Então o dataLayer deve ter 1 page_view_spa de "/politica-de-privacidade"
    E o GTM deve ter sido carregado uma vez
    E o gtag.js do GA4 não deve ser carregado direto

  Cenário: Só estatísticos libera o GA4 e mantém anúncios negados
    Dado que ainda não escolhi nada no aviso de cookies
    Quando eu acesso "/"
    E aceito só os cookies estatísticos
    Então o GTM deve ter sido carregado uma vez
    E o consentimento enviado ao GTM deve liberar só estatísticos

  Cenário: Rifa com Pix na tela: início, pagamento e compra vão uma vez para o GTM
    Dado que já aceitei os cookies
    E que o Pix dentro do site está ligado
    E que a rifa devolve um Pix válido
    E que o status do Pix da rifa fica "PENDENTE" e depois "APROVADO"
    E que "/mercadopago/verificar-pagamento" devolve um token válido
    E "/api/rifa/numeros-ocupados" devolve [3, 47, 201]
    Quando eu acesso "/rifa?utm_source=facebook&utm_medium=pago"
    E informo o e-mail "ana@email.com" e gero o Pix
    Então o dataLayer deve ter 1 evento "begin_checkout"
    E o dataLayer deve ter 1 evento "add_payment_info" com pagamento "pix"
    E devo ser levado para a escolha do número quando o Pix for aprovado
    E o dataLayer deve ter 1 compra da rifa "123456789" de 100 reais com 1 bilhete
    Quando eu recarrego a página
    Então o dataLayer deve ter 1 compra da rifa "123456789" de 100 reais com 1 bilhete
    E o GTM deve ter sido carregado

  Cenário: Doação com Pix na tela: Donate para o Meta e nenhum purchase no navegador
    Dado que já aceitei os cookies
    E que o Pix dentro do site está ligado
    E que "/api/doacao/criar-pix" devolve um Pix válido
    E que o status do Pix fica "PENDENTE" e depois "APROVADO"
    Quando eu acesso "/doar"
    E eu seleciono o valor pré-definido de R$ 50
    E informo o e-mail "ana@email.com" e gero o Pix
    Então devo ser levado para o agradecimento quando o Pix for aprovado
    E o dataLayer deve ter 1 evento "generate_lead"
    E o dataLayer deve ter 1 evento "doacao_concluida" com event_id "rastreio-teste"
    E o dataLayer não deve ter nenhum evento "purchase"
    E o Meta Pixel não deve ser carregado direto pelo site

  # gclid: clique no anúncio do Google Ads. Vai com a doação só com o aceite de marketing.
  Cenário: Doação no cartão com aceite de marketing leva o gclid do anúncio
    Dado que já aceitei os cookies
    E que "/api/doacao/criar-pagamento" devolve um link de pagamento válido
    Quando eu acesso "/doar?gclid=Cj0KCQteste_gclid-123"
    E eu seleciono o valor pré-definido de R$ 50
    E eu clico em "Doar agora"
    Então devo ser redirecionado para o link de pagamento do Mercado Pago
    E o gclid enviado ao backend deve ser "Cj0KCQteste_gclid-123"

  Cenário: Doação com Pix na tela e aceite de marketing leva o gclid do anúncio
    Dado que já aceitei os cookies
    E que o Pix dentro do site está ligado
    E que "/api/doacao/criar-pix" devolve um Pix válido
    E que o status do Pix fica "PENDENTE"
    Quando eu acesso "/doar?gclid=Cj0KCQteste_gclid-123"
    E eu seleciono o valor pré-definido de R$ 50
    E informo o e-mail "ana@email.com" e gero o Pix
    Então devo ver o QR code e o código copia e cola do Pix
    E o Pix deve ter sido pedido com o gclid "Cj0KCQteste_gclid-123"

  Cenário: Sem aceite de marketing, o gclid não vai para o backend
    Dado que "/api/doacao/criar-pagamento" devolve um link de pagamento válido
    Quando eu acesso "/doar?gclid=Cj0KCQteste_gclid-123"
    E eu seleciono o valor pré-definido de R$ 50
    E eu clico em "Doar agora"
    Então devo ser redirecionado para o link de pagamento do Mercado Pago
    E nenhum gclid deve ter sido enviado ao backend

  Cenário: O gclid do anúncio continua valendo depois de abrir a política de privacidade
    Dado que já aceitei os cookies
    E que "/api/doacao/criar-pagamento" devolve um link de pagamento válido
    Quando eu acesso "/doar?gclid=Cj0KCQteste_gclid-123"
    E rolo até o rodapé e clico em "Política de Privacidade"
    E volto para a doação pelo logo
    Então devo ser redirecionado para "/doar"
    Quando eu seleciono o valor pré-definido de R$ 50
    E eu clico em "Doar agora"
    Então devo ser redirecionado para o link de pagamento do Mercado Pago
    E o gclid enviado ao backend deve ser "Cj0KCQteste_gclid-123"

  Cenário: gclid malformado na URL é descartado
    Dado que já aceitei os cookies
    E que "/api/doacao/criar-pagamento" devolve um link de pagamento válido
    Quando eu acesso "/doar?gclid=curto%3Cscript%3E"
    E eu seleciono o valor pré-definido de R$ 50
    E eu clico em "Doar agora"
    Então devo ser redirecionado para o link de pagamento do Mercado Pago
    E nenhum gclid deve ter sido enviado ao backend
