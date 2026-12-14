// gclid: identificador do clique num anúncio do Google Ads (?gclid=...).
// Vai junto da doação para o backend ligar o pagamento à campanha, mas só
// com o aceite de marketing (quem decide é coletarRastreio, em identificadores.ts).
//
// Nada é gravado no navegador: o valor da URL de entrada fica só em memória,
// o que basta para sobreviver à navegação interna do site (SPA) e some ao fechar
// a aba. Depois do aceite, o Conversion Linker do Google grava o cookie _gcl_aw,
// que serve de reserva.

/** Mesmo formato aceito pelos backends (pagamentos e painel). */
export const GCLID_REGEX = /^[A-Za-z0-9_-]{10,500}$/;

let gclidDaEntrada: string | undefined;
let capturado = false;

function validar(valor: string | null | undefined): string | undefined {
  return valor && GCLID_REGEX.test(valor) ? valor : undefined;
}

function gclidDaUrl(): string | undefined {
  try {
    return validar(new URLSearchParams(window.location.search).get("gclid"));
  } catch {
    return undefined;
  }
}

/** _gcl_aw = "GCL.<timestamp>.<gclid>": o gclid é tudo depois do segundo ponto. */
function gclidDoCookie(): string | undefined {
  const par = document.cookie.split("; ").find((c) => c.startsWith("_gcl_aw="));
  if (!par) return undefined;
  let valor: string;
  try {
    valor = decodeURIComponent(par.slice("_gcl_aw=".length));
  } catch {
    return undefined;
  }
  const partes = valor.split(".");
  return partes.length >= 3 ? validar(partes.slice(2).join(".")) : undefined;
}

/**
 * Lê o gclid da URL de entrada. Chamado uma única vez em main.tsx, antes de
 * renderizar, para que nenhum redirecionamento apague a query antes da leitura.
 */
export function capturarGclidDaEntrada(): void {
  if (capturado) return;
  capturado = true;
  gclidDaEntrada = gclidDaUrl();
}

/** URL atual, depois a captura da entrada, depois o cookie _gcl_aw. Sempre validado. */
export function lerGclid(): string | undefined {
  return gclidDaUrl() ?? gclidDaEntrada ?? gclidDoCookie();
}
