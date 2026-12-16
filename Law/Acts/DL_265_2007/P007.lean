import Law.Common
import Law.Civil.GeralObrigacoes

/-!
# Decreto-Lei n.º 265/2007 (protection of animals during transport) — batch 007

## Formalized
Arts. 3 (authorization of transporters and means of transport; exemption for farmers of the Azores and Madeira),
5 (authorization and control of maritime transport and containers), 6 (validity of authorizations), 8 (road
transport in national territory: which rules of the Regulation apply), 14 (contra-ordenações), 16 (accessory
sanctions), 18 (allocation of the proceeds of coimas).

## Triaged (results/triage/DL_265_2007_007.jsonl)
Art. 17 (competence to apply coimas; where the auto de notícia is sent).

## Modelling choices and readings
* "o regulamento" is the EU Regulation on the protection of animals during transport; its provisions are not in the
  DB, so compliance with them is a `Bool` input, and art. 8 is modelled by *which* paragraphs of art. 6 of the
  Regulation apply (a list of paragraph numbers) plus flags for the other blocks.
* Distances are in metres. "Inferior a 50 km" is `< 50000`; "distância máxima de 65 km" is `≤ 65000`.
* Regions: continent, Azores, Madeira (all national territory).
* Art. 3 n.º 4: the exempt farmer needs no authorization, only to transmit the n.º 2 elements and the declaration.
  Every other transport of live animals needs the authorization of n.º 1.
* Art. 5 n.º 3: "vistoria a 10 % de contentores de uma série" is read as at least 10 % (rounded up: `10 * k ≥ n`).
  N.º 4: the 72-hour minimum advance is counted, by our reading, back from the departure of the ship (the text does not
  name the reference event). Times are hours on a common clock.
* Art. 6: five years from issue end on the corresponding day (art. 279 c) CC via `GeralObrigacoes.addYears`); the
  authorization is valid up to and including that day. "60 dias antes do termo" is read as a latest date for the
  renewal request (calendar days).
* Art. 8: n.º 3 says "aplica-se apenas", so it is checked first and excludes n.º 2 and n.º 4. N.º 2 does not say
  "apenas"; read literally it is cumulative with n.º 4 (`art6RegLiteral`). The alternative reading, n.º 2 as a
  complete special regime, is `art6RegEspecial`. `leituras_art8_divergem`: every continental farmer covered by n.º 2 is
  also covered by n.º 4, so on the literal reading the narrower list in n.º 2 c) (art. 6 n.ºs 1, 2, 5, 6) has no
  effect and paragraphs 3, 8 and 9 apply as well. Recorded as a note (two readings), not as a finding: n.º 2 does not
  say that it is exhaustive.
* Art. 14: amounts in cents. The minimum of 500 EUR applies to both kinds of agent. N.º 2 halves both limits for
  attempt and negligence. The frame does not depend on the alínea (the list is "designadamente").
* Art. 16: accessory sanctions require a coima in the same decision and a judgment of gravity/culpa (`Bool` input).
  Alíneas b) to f) last at most two years from the final decision; a) (seizure) has no time limit in the text.
* Art. 18: integer percentages (milli-percent `Rate`) on cents with floor division; the rounding remainder is given to
  the State (the text does not say).

## Consistency checks (theorems, no findings)
* `isencao_art3_e_art8_n3`: a commercial transport exempt under art. 3 n.º 4 falls under art. 8 n.º 3 b), so the
  authorization of art. 8 n.º 2 d) is not demanded of it — the two articles agree.
* `isencao_so_regioes_autonomas`, `n2_continente_implica_n4`, `art18_soma`, `coima_negligencia_dentro`.

## Findings
None.

## Left out / notes
* Art. 5 n.º 3 sends Azores inspections to the DGV itself while Madeira and the continent use the regional service:
  encoded as written.
* Art. 14 n.º 1 e) speaks of "autorização do transportador, prevista no artigo 6.º do regulamento" whereas art. 8 n.º 2
  d) cites art. 10 of the Regulation; the Regulation is not in the DB, so this is not checked.
* The contents of the requests (art. 3 n.º 2, art. 5 n.º 1) are encoded as completeness checks; the annex II document
  of art. 5 n.º 4 is not modelled.
-/

namespace Law.Acts.DL_265_2007.P007

open Law

/-! ## Common facts about a transport -/

inductive Regiao | continente | acores | madeira
  deriving DecidableEq, Repr

def Regiao.autonoma : Regiao → Bool
  | .continente => false
  | _ => true

/-- Facts about one transport of live animals. -/
structure Transporte where
  regiao : Regiao
  agricultor : Bool            -- carried out by a farmer
  animaisProprios : Bool       -- of his own animals
  meioProprio : Bool           -- in his own means of transport
  veiculoAgricola : Bool       -- with an agricultural vehicle
  rodoviario : Bool
  distanciaM : Nat             -- distance from the holding (metres)
  induzLucro : Bool            -- art. 8 n.º 1: induces or tends to produce profit, directly or indirectly
  transumancia : Bool          -- seasonal transhumance
  geografiaExige : Bool        -- geographical circumstances require the transport
  deriving Repr

/-! ## Art. 3 — authorization -/

/-- Source: DL 265/2007 [decreto] art. 3 n.º 4 (vigor 1900-01-01). Farmers of the Azores and Madeira carrying their own animals by road in their own means, under 50 km from the holding. -/
def isencaoRA (t : Transporte) : Bool :=
  t.regiao.autonoma && t.agricultor && t.animaisProprios && t.meioProprio && t.rodoviario
    && decide (t.distanciaM < 50000)

/-- Source: DL 265/2007 [decreto] art. 3 n.º 1 (vigor 1900-01-01). Every transport of live animals needs the authorization of the director-general, except the case of n.º 4. -/
def exigeAutorizacao (t : Transporte) : Bool := !isencaoRA t

/-- Elements of the request for authorization (art. 3 n.º 2 a)–e)) and the fee (n.º 3). -/
structure RequerimentoArt3 where
  nomeDomicilio : Bool
  contactos : Bool
  tipoMeioMatricula : Bool     -- type of means; registration plate when by road
  especies : Bool
  declaracaoArt10 : Bool       -- commitment to art. 10 n.º 1 b) of the Regulation
  comprovativoTaxa : Bool

/-- Source: DL 265/2007 [decreto] art. 3 n.ºs 2 e 3 (vigor 1900-01-01). The request contains elements a) to e) and is accompanied by proof of payment of the fee. -/
def requerimentoArt3Completo (r : RequerimentoArt3) : Bool :=
  r.nomeDomicilio && r.contactos && r.tipoMeioMatricula && r.especies && r.declaracaoArt10 && r.comprovativoTaxa

/-- Source: DL 265/2007 [decreto] art. 3 n.ºs 1 e 4 (vigor 1900-01-01). Compliance: authorized, or (exempt case) the n.º 2 elements transmitted to the regional DGV services and the commitment declaration presented. -/
def cumpreArt3 (t : Transporte) (autorizado transmitiuElementos apresentouDeclaracao : Bool) : Bool :=
  if isencaoRA t then transmitiuElementos && apresentouDeclaracao else autorizado

theorem isencao_so_regioes_autonomas (t : Transporte) (h : t.regiao = .continente) :
    exigeAutorizacao t = true := by
  simp [exigeAutorizacao, isencaoRA, h, Regiao.autonoma]

theorem isencao_corte_50km (t : Transporte) (h : 50000 ≤ t.distanciaM) : exigeAutorizacao t = true := by
  have : decide (t.distanciaM < 50000) = false := by simp; omega
  simp [exigeAutorizacao, isencaoRA, this]

/-! ## Art. 5 — maritime transport and containers -/

/-- Source: DL 265/2007 [decreto] art. 5 n.º 1 (vigor 1900-01-01). Sea transport of animals between two of continent, Azores and Madeira depends on authorization of the director-general. -/
def exigeAutorizacaoMaritima (origem destino : Regiao) : Bool := decide (origem ≠ destino)

/-- Elements of the request (art. 5 n.º 1 a)–d)) and the fee (n.º 2). -/
structure RequerimentoArt5 where
  nomeDomicilio : Bool
  contactos : Bool
  contentores : Bool
  especies : Bool
  comprovativoTaxa : Bool

/-- Source: DL 265/2007 [decreto] art. 5 n.ºs 1 e 2 (vigor 1900-01-01). The request has elements a) to d) and proof of payment of the fee. -/
def requerimentoArt5Completo (r : RequerimentoArt5) : Bool :=
  r.nomeDomicilio && r.contactos && r.contentores && r.especies && r.comprovativoTaxa

inductive EntidadeVistoria | dgv | servicoRegional (r : Regiao)
  deriving DecidableEq, Repr

/-- Source: DL 265/2007 [decreto] art. 5 n.º 3 (vigor 1900-01-01). The inspection is done by the regional DGV service of the area where the means of transport is, or by the DGV if it is in the Azores. -/
def entidadeVistoria (localizacao : Regiao) : EntidadeVistoria :=
  if localizacao = .acores then .dgv else .servicoRegional localizacao

/-- Source: DL 265/2007 [decreto] art. 5 n.º 3 (vigor 1900-01-01). Inspecting `k` containers of a series of `n` covers at least 10 %. -/
def vistoriaSuficiente (n k : Nat) : Bool := decide (n ≤ 10 * k) && decide (k ≤ n)

/-- Smallest sample satisfying art. 5 n.º 3. -/
def amostraMinima (n : Nat) : Nat := (n + 9) / 10

theorem amostraMinima_suficiente (n : Nat) : vistoriaSuficiente n (amostraMinima n) = true := by
  simp [vistoriaSuficiente, amostraMinima]; omega

theorem amostraMinima_minima (n k : Nat) (h : vistoriaSuficiente n k = true) : amostraMinima n ≤ k := by
  simp [vistoriaSuficiente, amostraMinima] at *; omega

/-- Source: DL 265/2007 [decreto] art. 5 n.º 4 (vigor 1900-01-01). The regional service of the port of departure sends the annex II document to that of the port of arrival at least 72 hours in advance (hours; reference: departure). -/
def envioTempestivo (horaEnvio horaPartida : Nat) : Bool := decide (horaEnvio + 72 ≤ horaPartida)

/-! ## Art. 6 — validity -/

/-- Source: DL 265/2007 [decreto] art. 6 (vigor 2008-08-09). Authorizations of arts. 3, 4 and 5 are valid for five years from the date of issue. -/
def termoValidade (emissao : Date) : Date := Law.Civil.GeralObrigacoes.addYears emissao 5

/-- Source: DL 265/2007 [decreto] art. 6 (vigor 2008-08-09). The authorization is in force on day `d`. -/
def autorizacaoValida (emissao d : Date) : Bool := decide (emissao ≤ d) && decide (d ≤ termoValidade emissao)

/-- Source: DL 265/2007 [decreto] art. 6 (vigor 2008-08-09). Last day to request the new authorization: 60 days before the end of validity. -/
def limitePedidoRenovacao (emissao : Date) : Date :=
  Date.ofDays ((termoValidade emissao).toDays - 60)

/-- Source: DL 265/2007 [decreto] art. 6 (vigor 2008-08-09). The renewal request is on time. -/
def pedidoRenovacaoTempestivo (emissao pedido : Date) : Bool := decide (pedido ≤ limitePedidoRenovacao emissao)

example : termoValidade ⟨2020, 3, 15⟩ = ⟨2025, 3, 15⟩ := by decide
example : limitePedidoRenovacao ⟨2020, 3, 15⟩ = ⟨2025, 1, 14⟩ := by decide +kernel
example : termoValidade ⟨2016, 2, 29⟩ = ⟨2021, 2, 28⟩ := by decide

/-! ## Art. 8 — road transport in national territory -/

/-- Source: DL 265/2007 [decreto] art. 8 n.º 1 (vigor 2008-08-09). Commercial transport: any that induces or tends to produce a profit, directly or indirectly (an immediate exchange is not required). -/
def comercial (t : Transporte) : Bool := t.induzLucro

/-- Source: DL 265/2007 [decreto] art. 8 n.º 3 (vigor 2008-08-09). Cases a) (farmers' seasonal transhumance with agricultural vehicles or their own means, where geography requires) and b) (commercial road transport by farmers in the Azores and Madeira, own animals and means, under 50 km). -/
def casoN3 (t : Transporte) : Bool :=
  (t.agricultor && (t.veiculoAgricola || t.meioProprio) && t.geografiaExige && t.transumancia)
  || (t.rodoviario && comercial t && t.regiao.autonoma && t.agricultor && t.meioProprio && t.animaisProprios
      && decide (t.distanciaM < 50000))

/-- Source: DL 265/2007 [decreto] art. 8 n.º 2 (vigor 2008-08-09). Commercial transport by farmers of their own animals in their own means under 50 km within national territory. -/
def casoN2 (t : Transporte) : Bool :=
  comercial t && t.agricultor && t.animaisProprios && t.meioProprio && decide (t.distanciaM < 50000)

/-- Source: DL 265/2007 [decreto] art. 8 n.ºs 4 e 5 (vigor 2008-08-09). Commercial transport within national territory up to 65 km from the holding of origin, except commercial road transport in the Azores and Madeira. -/
def casoN4 (t : Transporte) : Bool :=
  comercial t && decide (t.distanciaM ≤ 65000) && !(t.rodoviario && t.regiao.autonoma)

/-- What art. 8 makes applicable. `art6Reg = none` means art. 8 sets no restriction (the Regulation applies in full). -/
structure RegimeArt8 where
  apenasArts3e27 : Bool        -- n.º 3
  art6Reg : Option (List Nat)  -- paragraphs of art. 6 of the Regulation
  exigeAutorizacaoArt3 : Bool  -- n.º 2 d)
  deriving Repr

/-- Source: DL 265/2007 [decreto] art. 8 n.ºs 2 a 5 (vigor 2008-08-09). Literal reading: n.º 3 ("apenas") excludes the rest; n.º 2 and n.º 4 are cumulative. -/
def regimeArt8Literal (t : Transporte) : RegimeArt8 :=
  if casoN3 t then ⟨true, some [], false⟩
  else
    let p2 := if casoN2 t then [1, 2, 5, 6] else []
    let p4 := if casoN4 t then [1, 2, 3, 5, 6, 8, 9] else []
    ⟨false, if casoN2 t || casoN4 t then some (p2 ++ p4.filter (fun x => !p2.contains x)) else none, casoN2 t⟩

/-- Source: DL 265/2007 [decreto] art. 8 n.ºs 2 a 5 (vigor 2008-08-09). Alternative reading: n.º 2 is a complete special regime that displaces n.º 4. -/
def regimeArt8Especial (t : Transporte) : RegimeArt8 :=
  if casoN3 t then ⟨true, some [], false⟩
  else if casoN2 t then ⟨false, some [1, 2, 5, 6], true⟩
  else if casoN4 t then ⟨false, some [1, 2, 3, 5, 6, 8, 9], false⟩
  else ⟨false, none, false⟩

theorem n2_continente_implica_n4 (t : Transporte) (hc : t.regiao = .continente) (h : casoN2 t = true) :
    casoN4 t = true := by
  cases hl : comercial t <;> simp_all [casoN2, casoN4, Regiao.autonoma] <;> omega

/-- On the literal reading a continental farmer under n.º 2 must also comply with art. 6 n.ºs 3, 8, 9 of the
Regulation (via n.º 4); on the special reading he need not. -/
theorem leituras_art8_divergem (t : Transporte) (hc : t.regiao = .continente) (h : casoN2 t = true)
    (h3 : casoN3 t = false) :
    (regimeArt8Literal t).art6Reg = some [1, 2, 5, 6, 3, 8, 9] ∧
    (regimeArt8Especial t).art6Reg = some [1, 2, 5, 6] := by
  have h4 := n2_continente_implica_n4 t hc h
  simp [regimeArt8Literal, regimeArt8Especial, h, h3, h4]

/-- Art. 3 n.º 4 and art. 8 n.º 3 b) agree: an exempt commercial transport is under the "apenas arts. 3 and 27" regime,
so art. 8 n.º 2 d) (authorization) is not demanded of it. -/
theorem isencao_art3_e_art8_n3 (t : Transporte) (h : isencaoRA t = true) (hc : comercial t = true) :
    (regimeArt8Literal t).apenasArts3e27 = true ∧ (regimeArt8Literal t).exigeAutorizacaoArt3 = false := by
  have : casoN3 t = true := by
    simp [isencaoRA, comercial, casoN3] at *
    simp [h, hc]
  simp [regimeArt8Literal, this]

/-! ## Art. 14 — contra-ordenações -/

inductive Agente | singular | colectiva
  deriving DecidableEq, Repr

/-- Alíneas of art. 14 n.º 1 (the list is exemplary: "designadamente"); `outra` is any other violation of the
Regulation or of this decree-law. -/
inductive Alinea | a | b | c | d | e | f | g | h | i | j | l | m | n | o | p | q | r | s | outra
  deriving DecidableEq, Repr

/-- Source: DL 265/2007 [decreto] art. 14 n.ºs 1 e 2 (vigor 2008-08-09). Coima frame (min, max) in cents: 500 EUR to 3 740 EUR (natural person) or 44 890 EUR (legal person); attempt and negligence halve both limits. -/
def molduraCoima (_al : Alinea) (ag : Agente) (tentativaOuNegligencia : Bool) : Cents × Cents :=
  let base : Cents × Cents := match ag with
    | .singular => (50000, 374000)
    | .colectiva => (50000, 4489000)
  if tentativaOuNegligencia then (base.1 / 2, base.2 / 2) else base

/-- Source: DL 265/2007 [decreto] art. 14 n.º 1 a) (vigor 2008-08-09). The exempt farmer of art. 3 n.º 4 who did not comply with it commits the offence of a). -/
def infracaoAlineaA (t : Transporte) (transmitiuElementos apresentouDeclaracao : Bool) : Bool :=
  isencaoRA t && !(transmitiuElementos && apresentouDeclaracao)

theorem coima_moldura_valida (al : Alinea) (ag : Agente) (n : Bool) :
    (molduraCoima al ag n).1 < (molduraCoima al ag n).2 := by
  cases ag <;> cases n <;> simp [molduraCoima]

/-- Attempt/negligence: the halved minimum (250 EUR) is below the full minimum, and the halved maximum is still above
the full minimum, so the two frames overlap. -/
theorem coima_negligencia_dentro (al : Alinea) (ag : Agente) :
    (molduraCoima al ag true).1 < (molduraCoima al ag false).1 ∧
    (molduraCoima al ag false).1 < (molduraCoima al ag true).2 := by
  cases ag <;> simp [molduraCoima]

/-! ## Art. 16 — accessory sanctions -/

inductive SancaoAcessoria
  | apreensao | interdicaoProfissao | privacaoSubsidio | privacaoFeiras | encerramento | suspensaoAutorizacoes
  deriving DecidableEq, Repr

/-- Source: DL 265/2007 [decreto] art. 16 n.º 2 (vigor 1900-01-01). Maximum duration in months: two years for b) to f); none stated for a). -/
def duracaoMaximaMeses : SancaoAcessoria → Option Nat
  | .apreensao => none
  | _ => some 24

/-- Source: DL 265/2007 [decreto] art. 16 n.ºs 1 e 2 (vigor 1900-01-01). An accessory sanction may be applied together with a coima, if justified by gravity and culpa, within the maximum duration. -/
def sancaoAdmissivel (s : SancaoAcessoria) (comCoima gravidadeCulpaJustificam : Bool) (meses : Nat) : Bool :=
  comCoima && gravidadeCulpaJustificam &&
    match duracaoMaximaMeses s with
    | none => true
    | some mx => decide (meses ≤ mx)

/-- Source: DL 265/2007 [decreto] art. 16 n.º 2 (vigor 1900-01-01). Latest end of a b)–f) sanction: two years counted from the final conviction. -/
def fimMaximoSancao (decisaoDefinitiva : Date) : Date := Law.Civil.GeralObrigacoes.addYears decisaoDefinitiva 2

theorem sem_coima_sem_sancao (s : SancaoAcessoria) (g : Bool) (m : Nat) : sancaoAdmissivel s false g m = false := by
  simp [sancaoAdmissivel]

/-! ## Art. 18 — allocation of coimas -/

/-- Source: DL 265/2007 [decreto] art. 18 a) b) c) (vigor 1900-01-01). Shares in milli-percent: 10 % to the entity that drew up the auto, 30 % to the DGV, 60 % to the State. -/
def quotaAuto : Rate := 10000
def quotaDGV : Rate := 30000
def quotaEstado : Rate := 60000

/-- Source: DL 265/2007 [decreto] art. 18 (vigor 1900-01-01). Split of a coima `x` (cents): auto, DGV, State (State takes the rounding remainder). -/
def repartir (x : Cents) : Cents × Cents × Cents :=
  let a := x * quotaAuto / 100000
  let d := x * quotaDGV / 100000
  (a, d, x - a - d)

theorem art18_soma_quotas : quotaAuto + quotaDGV + quotaEstado = 100000 := by decide

theorem art18_soma (x : Cents) : (repartir x).1 + (repartir x).2.1 + (repartir x).2.2 = x := by
  simp only [repartir, quotaAuto, quotaDGV]; unfold Cents at *; omega

theorem art18_estado_pelo_menos_60 (x : Cents) : x * quotaEstado / 100000 ≤ (repartir x).2.2 := by
  simp only [repartir, quotaAuto, quotaDGV, quotaEstado]; unfold Cents at *; omega

end Law.Acts.DL_265_2007.P007
