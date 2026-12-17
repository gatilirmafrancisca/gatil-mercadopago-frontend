/**
 * Compartilhar a página de doação: menu nativo no celular, link copiado no computador.
 * Sempre o endereço limpo de /doar, sem query: assim o gclid e as UTMs de quem
 * compartilha não vão parar com terceiros, e a página de agradecimento não
 * compartilha a si mesma.
 */
export function compartilhar() {
  const url = `${window.location.origin}/doar`;
  if (navigator.share) {
    navigator.share({ title: "Gatil Irmã Francisca", url }).catch(() => {});
  } else {
    navigator.clipboard?.writeText(url).catch(() => {});
  }
}
