import Law.Common

/-!
# DL 166/2019 (regime jurídico da atividade profissional do marítimo), part 13

## Articles formalized (all in the decreto, vigor as shown by the DB)
2 (scope; STCW and STCW-F sub-scopes), 3 (who is a marítimo, who may inscribe, who may work), 9 (medical
certificate: age 16, validity 2 years / 1 year, urgency waiver of 3 months), 16 (categories; marinheiro praticante
limited to 3 years, 5 for fishing), 17 (functions of another / a lower category; 1 year in the last 5),
19 (special authorisation for the next-higher category; 12-month extension; command only in force majeure, 60 days),
31 (certificates; the "diversos" never expire), 36 (STCW-F certificates on fishing vessels ≥ 24 m),
38 (revalidation at most every 5 years; tankers; certificates issued until 2017-01-01), 39 (certificates of
dispensation: 6 months, 30 days for command / chief engineer), 42 (authentication lapses with the certificate and
in any case after 5 years), 44 (recognition decision in 10 days; refusal iff a requirement of n.º 1 fails),
51 (conditional embarkation for at most 90 days, not for radio officers on seagoing ships), 52 and 57 (decision in
90 days; refusal on non-confirmation of authenticity), 54 (third-State certificates; unilateral recognition after
18 months; review at most every 5 years and cessation), 58 (inscription: mandatory for Portuguese, optional for
others), 59 (single request, required documents, 10-day inscription), 60 (suspension after fewer than 12 months of
activity in 5 years; lifting), 63 (DMar valid 10 years), 68 (nationality rule, 40 % cap, master excluded),
70 (crew list: needed to operate, valid at most 1 year as a rule), 75 (alcohol thresholds and conversion),
82 (split of fees 87.5 / 10 / 2.5 %).
Triaged: none.

## Modelling choices and readings
* Ages are completed years. "Maior de 16 anos" (3 n.º 2, 58 n.º 1) is read as "has completed 16", the same
  threshold as 9 n.º 1 a) "pelo menos, 16 anos" (`maiorDe16`). Under the strict reading (age > 16) a 16-year-old
  could obtain a medical certificate but not inscribe (`idade_leituras_divergem`); not a finding, a note.
* Periods in months or years are added to dates with day clamping (`addMonths`); "N dias" uses `Date.addDays`. A
  thing "valid for N years from t" is valid on days strictly before t + N years.
* 2 n.º 1: the DB text reads "navios embarcações" (missing "e"/"ou"); harmless. 2 n.º 6 opens with "Sem prejuízo
  do disposto no número anterior", which literally would let n.º 5 prevail and leave n.º 6 nothing to add for
  research vessels; it is read as the intended exception to n.º 5 (`aplica2`); the literal alternative is
  `aplica2Literal`, and the two differ exactly on public research / training vessels caught by n.º 5
  (`aplica2_leituras_divergem`). n.º 7 covers Portuguese seafarers on foreign-flag ships only, so a Portuguese
  seafarer on a ship of the Madeira register (n.º 4) is outside the decree while one on a foreign flag is inside
  (`rinm_vs_bandeira_estrangeira`).
* 9 n.º 3: "menores de 18 anos ou com mais de 50 anos" = age < 18 or age > 50 at issue; the 2-year / 1-year values
  are maxima (`validadeMaxCertMedico`).
* 17 n.º 2 b) and 60 n.º 1 count months of activity in the last 60 months (an input). 60 n.º 1 ("não tenha exercido
  essa atividade profissional durante, pelo menos, 12 meses, seguidos ou interpolados, nos últimos cinco anos") is
  read as "fewer than 12 months of activity in the last 5 years" (`suspenso60`).
* 19 n.º 4 caps only the extension (12 months); the initial period is left to the despacho (input). Art. 19 n.º 5
  allows 60 days of command while 39 n.º 5 caps a dispensation for command at 30 days; they are different
  instruments (national category vs STCW certificate), so this is a note (`comando19_vs_dispensa39`).
* 44 n.º 1 lists criteria "nomeadamente", but n.º 4 makes their non-observance the ground of refusal: the decision
  is "deferir iff a), b), c)" (`deferimento44`).
* 68 n.º 2: "até ao limite de 40 % da respetiva tripulação a bordo" is checked exactly, `100·k ≤ 40·n`; the
  exceptional cases are a `Bool`; for fishing vessels (n.º 3) the agreed limit is an optional milli-percent input.
  N.º 4: the master must be of a n.º 1 nationality whatever the cap.
* 75: blood alcohol in mg/l (0,05 % read as 0,05 g per 100 ml = 500 mg/l), breath alcohol in µg/l; the n.º 3
  conversion is blood(mg/l) = 2.3 · breath(µg/l). N.º 3 calls the breath value "Taxa Anual Efetiva", an obvious
  slip for "teor de álcool no ar expirado"; harmless.
* 82: shares are floor(total · rate); the rates sum to 100 % (`repartição82_soma`).
* Judgement calls ("manifesta urgência", "manifesta imprevisibilidade", "daí não advém perigo", "força maior",
  "casos excecionais devidamente justificados", aptidão física) are `Bool` inputs.

## Findings
1. 75 n.os 2–3: the thresholds «0,05 % de alcoolemia no sangue ou a 0,25 mg/l de teor de álcool no ar expirado»
   are not equivalent under the article's own conversion «1 mg de álcool por litro de ar expirado é equivalente a
   2,3 g de álcool por litro de sangue»: 0,25 mg/l of breath converts to 0,575 g/l, and 0,05 % (0,5 g/l)
   corresponds to about 0,217 mg/l. A breath reading from 0,218 to 0,249 mg/l is below the breath threshold but,
   converted under n.º 3, at or above the blood threshold (`alcool_leituras_divergem`). Depends on 0,05 % meaning
   g/100 ml and on n.º 3 being used to convert breath readings into TAS.
2. 60 n.º 2 / n.º 3 b) iii): a suspended seafarer may not «exercer funções a bordo de navios ou embarcações», yet
   one way to lift the suspension is «desempenho de função correspondente a categoria inferior ou embarque para
   além da lotação mínima de segurança ... durante um período mínimo de um mês». If that month must be served
   after the suspension, a seafarer who obeys n.º 2 can never use b) iii) (`levantamento_biii_inalcancavel`); if
   any past month counts, a seafarer suspended under n.º 1 who once served a month in a lower category has the
   suspension lifted at once, with no retraining (`levantamento_biii_imediato`). Depends on n.º 2 having no
   implicit exception for the b) iii) month.
3. 54 n.º 4 makes the agreements of n.º 1 «e na alínea d) do número anterior» (unilateral recognition) cease
   immediately when «A Comissão Europeia tenha confirmado ... os requisitos da Convenção STCW» stops holding. In the
   unilateral case the Commission has, by hypothesis of n.º 3, not decided, and the confirmation of n.º 3 c) is by
   the administração marítima, not the Commission. Read literally, every unilateral recognition ceases as soon as
   it is made (`reconhecimento_unilateral_cessa`). Depends on reading «deixe de estar verificada» as "is not
   verified" and on the Commission's confirmation being given only through its recognition decision.

## Left out
The portarias referred to (medical certificate model, functional content of categories, certificate types and
validity, authentication model); the Portaria 342/2015 fee amounts (82 n.º 1); section A-I/11 of the STCW Code
(competence is an input); the Código do Trabalho rule cited in 3 n.º 2 (not read; the age is taken from 3 n.º 2
itself); internal competences and procedures (31 n.º 1, 38 n.º 4, 59 n.os 3–5, 60 n.º 4, 82 n.os 4–8).
-/

namespace Law.Acts.DL_166_2019.P013

open Law

/-! ## Helpers -/

/-- `k` months after `t`, clamping the day to the length of the target month. -/
def addMonths (t : Date) (k : Nat) : Date :=
  let m0 := t.m - 1 + k
  let y := t.y + m0 / 12
  let m := m0 % 12 + 1
  ⟨y, m, min t.d (Date.daysInMonth y m)⟩

/-- `k` years after `t` (29 Feb clamps to 28 Feb). -/
def addYears (t : Date) (k : Nat) : Date := addMonths t (12 * k)

/-- "Maior de 16 anos" read as having completed 16 years. -/
def maiorDe16 (age : Nat) : Bool := decide (16 ≤ age)

/-- Strict alternative reading of "maior de 16 anos" (older than 16). -/
def maiorDe16Estrito (age : Nat) : Bool := decide (16 < age)

/-! ## Art. 2 — scope -/

inductive TipoEmbarcacao
  | comercio | pesca | trafegoLocal | auxiliar | reboque | investigacao | formacao | plataforma | outra
  deriving DecidableEq, Repr

structure Embarcacao where
  tipo : TipoEmbarcacao
  bandeiraNacional : Bool
  /-- Registered in the Registo Internacional de Navios da Madeira (n.º 4). -/
  rinm : Bool
  /-- n.º 5 a): navy or State ship exclusively in non-commercial governmental service. -/
  estadoNaoComercial : Bool
  /-- n.º 5 b): exclusively in non-maritime inland waters. -/
  aguasInterioresNaoMaritimas : Bool
  /-- n.º 5 c): pleasure craft not used commercially. -/
  recreioNaoComercial : Bool
  /-- n.º 5 d): traditional or primitive wooden construction. -/
  madeiraTradicional : Bool
  /-- n.º 5 e): in the service of the security forces. -/
  forcasSeguranca : Bool
  /-- n.º 6: research or training vessel owned by a body of the direct or indirect Administration. -/
  investigacaoFormacaoPublica : Bool
  /-- "Navio de mar" in the sense of n.º 2. -/
  navioDeMar : Bool
  comprimentoCm : Nat
  deriving Repr

/-- Source: DL 166/2019 [decreto] art. 2 n.º 1 (vigor 1900-01-01). Kinds of vessel listed in n.º 1. -/
def tipoN1 : TipoEmbarcacao → Bool
  | .comercio | .pesca | .trafegoLocal | .auxiliar | .reboque | .investigacao | .plataforma => true
  | _ => false

/-- Source: DL 166/2019 [decreto] art. 2 n.º 5 (vigor 1900-01-01). The vessel is in an excluded class a) to e). -/
def excluida5 (v : Embarcacao) : Bool :=
  v.estadoNaoComercial || v.aguasInterioresNaoMaritimas || v.recreioNaoComercial || v.madeiraTradicional
    || v.forcasSeguranca

/-- Source: DL 166/2019 [decreto] art. 2 n.os 1, 4, 5, 6, 7 (vigor 1900-01-01). The decree applies to a seafarer
on board `v` (`portugues`: the seafarer has Portuguese nationality); n.º 6 read as an exception to n.º 5. -/
def aplica2 (v : Embarcacao) (portugues : Bool) : Bool :=
  if v.rinm then false
  else if excluida5 v && !v.investigacaoFormacaoPublica then false
  else if v.bandeiraNacional then tipoN1 v.tipo || v.investigacaoFormacaoPublica
  else portugues

/-- Source: DL 166/2019 [decreto] art. 2 n.os 5, 6 (vigor 1900-01-01). Literal alternative: "sem prejuízo do disposto
no número anterior" lets n.º 5 prevail over n.º 6. -/
def aplica2Literal (v : Embarcacao) (portugues : Bool) : Bool :=
  if v.rinm then false
  else if excluida5 v then false
  else if v.bandeiraNacional then tipoN1 v.tipo || v.investigacaoFormacaoPublica
  else portugues

/-- Source: DL 166/2019 [decreto] art. 2 n.º 2 (vigor 1900-01-01). STCW provisions: seagoing ships (platforms
included) under the national flag, fishing vessels excepted. -/
def ambitoSTCW (v : Embarcacao) : Bool :=
  v.navioDeMar && v.bandeiraNacional && v.tipo != .pesca

/-- Source: DL 166/2019 [decreto] art. 2 n.º 3 (vigor 1900-01-01). STCW-F provisions: fishing vessels of 24 m or
more. -/
def ambitoSTCWF (v : Embarcacao) : Bool :=
  v.tipo == .pesca && decide (2400 ≤ v.comprimentoCm)

/-- A public research vessel in exclusively non-commercial governmental service. -/
def navioInvestigacaoEstado : Embarcacao :=
  { tipo := .investigacao, bandeiraNacional := true, rinm := false, estadoNaoComercial := true,
    aguasInterioresNaoMaritimas := false, recreioNaoComercial := false, madeiraTradicional := false,
    forcasSeguranca := false, investigacaoFormacaoPublica := true, navioDeMar := true, comprimentoCm := 5000 }

theorem aplica2_leituras_divergem :
    aplica2 navioInvestigacaoEstado false = true ∧ aplica2Literal navioInvestigacaoEstado false = false := by
  decide

/-- The two readings of n.º 6 differ only on vessels caught by n.º 5 that are public research / training vessels. -/
theorem aplica2_leituras_so_divergem_em_n6 (v : Embarcacao) (p : Bool)
    (h : aplica2 v p ≠ aplica2Literal v p) : excluida5 v = true ∧ v.investigacaoFormacaoPublica = true := by
  unfold aplica2 aplica2Literal at h
  cases v.rinm <;> cases hx : excluida5 v <;> cases hi : v.investigacaoFormacaoPublica <;> simp_all

/-- A Portuguese seafarer is outside the decree on a Madeira-register ship but inside it on any foreign-flag
merchant ship. -/
theorem rinm_vs_bandeira_estrangeira (v : Embarcacao) (hr : v.rinm = true) (w : Embarcacao)
    (hw : w.rinm = false) (hf : w.bandeiraNacional = false) (hx : excluida5 w = false) :
    aplica2 v true = false ∧ aplica2 w true = true := by
  simp [aplica2, hr, hw, hf, hx]

/-! ## Art. 3 and 58 — who is a seafarer, inscription -/

/-- Source: DL 166/2019 [decreto] art. 3 n.º 2 (vigor 1900-01-01). May inscribe as a seafarer: over 16, physically
and mentally fit, duly qualified (international instruments reserved). -/
def podeInscrever3 (idade : Nat) (apto habilitado : Bool) : Bool :=
  maiorDe16 idade && apto && habilitado

/-- Source: DL 166/2019 [decreto] art. 3 n.os 3, 4 (vigor 1900-01-01). May exercise the profession: inscribed with
the maritime administration, or a seafarer of another country whose qualifications it has recognised. -/
def podeExercer3 (inscrito maritimoOutroPais qualificacoesReconhecidas : Bool) : Bool :=
  inscrito || (maritimoOutroPais && qualificacoesReconhecidas)

inductive Nacionalidade
  | portuguesa | ueEee | cplp | terceiro
  deriving DecidableEq, Repr

inductive Inscricao
  | obrigatoria | facultativa | vedada
  deriving DecidableEq, Repr

/-- Source: DL 166/2019 [decreto] art. 58 n.os 1–3 (vigor 1900-01-01). Status of the inscription of a person who
wants to work as crew: mandatory for Portuguese over 16, optional for EU/EEE/CPLP nationals (and merely optional for
those recognised under art. 3 n.º 4) and for resident third-country nationals. `elegivel` is art. 3 n.º 2. -/
def inscricao58 (nac : Nacionalidade) (idade : Nat) (residente elegivel : Bool) : Inscricao :=
  if !(maiorDe16 idade && elegivel) then .vedada
  else match nac with
    | .portuguesa => .obrigatoria
    | .ueEee | .cplp => .facultativa
    | .terceiro => if residente then .facultativa else .vedada

/-- Source: DL 166/2019 [decreto] art. 58 n.º 4 (vigor 1900-01-01). One inscription per seafarer. -/
def inscricoesValidas58 (n : Nat) : Bool := n == 1

/-- Source: DL 166/2019 [decreto] art. 9 n.º 1 (vigor 1900-01-01). Candidate for a medical certificate: at least
16, identified, meets the fitness standards. -/
def candidatoCertMedico9 (idade : Nat) (identificado apto : Bool) : Bool :=
  decide (16 ≤ idade) && identificado && apto

/-- Under the chosen reading arts. 3, 9 and 58 share the age threshold; under the strict reading of "maior de 16"
a 16-year-old could get a medical certificate but not inscribe. -/
theorem idade_leituras_divergem :
    (∀ a, maiorDe16 a = candidatoCertMedico9 a true true) ∧
    candidatoCertMedico9 16 true true = true ∧ maiorDe16Estrito 16 = false := by
  refine ⟨fun a => ?_, by decide, by decide⟩
  simp [maiorDe16, candidatoCertMedico9]

/-! ## Art. 9 — medical certificate -/

/-- Source: DL 166/2019 [decreto] art. 9 n.os 2, 3 (vigor 1900-01-01). Maximum validity in years: 2, reduced to 1
for seafarers under 18 or over 50. -/
def validadeMaxCertMedico (idade : Nat) : Nat :=
  if idade < 18 || 50 < idade then 1 else 2

/-- Source: DL 166/2019 [decreto] art. 9 n.os 2–4 (vigor 1900-01-01). A certificate issued on `emissao` with the
validity `anos` stated on it is lawful (at most the maximum) and covers day `t`. -/
def certMedicoValido (idade : Nat) (emissao : Date) (anos : Nat) (t : Date) : Bool :=
  decide (anos ≤ validadeMaxCertMedico idade) && decide (emissao ≤ t) && decide (t < addYears emissao anos)

/-- Source: DL 166/2019 [decreto] art. 9 n.º 5 (vigor 1900-01-01). Urgency authorisation to work without a valid
certificate until the next port of call: manifest urgency, authorisation of at most 3 months, and a certificate that
lapsed no more than 3 months before (dates: lapse, start and end of authorisation). -/
def autorizacaoUrgencia9 (manifestaUrgencia : Bool) (caducidade inicio fim : Date) : Bool :=
  manifestaUrgencia && decide (fim ≤ addMonths inicio 3) && decide (caducidade ≤ inicio)
    && decide (inicio ≤ addMonths caducidade 3)

/-- The validity drops from 2 years to 1 at 51 and rises from 1 to 2 at 18. -/
theorem certMedico_degraus :
    validadeMaxCertMedico 17 = 1 ∧ validadeMaxCertMedico 18 = 2 ∧
    validadeMaxCertMedico 50 = 2 ∧ validadeMaxCertMedico 51 = 1 := by decide

/-! ## Art. 16 and 17 — categories and functions -/

inductive Escalao | oficiais | mestranca | marinhagem
  deriving DecidableEq, Repr

/-- Source: DL 166/2019 [decreto] art. 16 n.º 4 (vigor 2025-03-25). Maximum stay as marinheiro praticante, in years:
3, or 5 when exclusively for functions on fishing vessels. -/
def permanenciaMaxPraticante (soPesca : Bool) : Nat := if soPesca then 5 else 3

/-- Source: DL 166/2019 [decreto] art. 16 n.º 4 (vigor 2025-03-25). The praticante who entered on `entrada` may still
hold the category on `t`. -/
def praticanteDentroPrazo (soPesca : Bool) (entrada t : Date) : Bool :=
  decide (t < addYears entrada (permanenciaMaxPraticante soPesca))

/-- Relation of the target category to the one held. -/
inductive RelacaoCategoria | propria | inferiorMesmaSeccao | outra
  deriving DecidableEq, Repr

/-- Source: DL 166/2019 [decreto] art. 17 n.os 1–3 (vigor 1900-01-01). May exercise the functions of a category: its
own; a lower category of the same section (deck or engine); any other category if it is recorded on the electronic
DMar and was exercised for at least 12 months in the last 5 years. -/
def podeExercerFuncoes17 (rel : RelacaoCategoria) (averbadaDMarEletronico : Bool)
    (mesesNaCategoriaUltimos5Anos : Nat) : Bool :=
  match rel with
  | .propria | .inferiorMesmaSeccao => true
  | .outra => averbadaDMarEletronico && decide (12 ≤ mesesNaCategoriaUltimos5Anos)

/-- Source: DL 166/2019 [decreto] art. 17 n.º 3 (vigor 1900-01-01). Service in lower functions does not count for
career progression or STCW / STCW-F certification. -/
def contaParaProgressao17 (rel : RelacaoCategoria) : Bool := rel != .inferiorMesmaSeccao

/-! ## Art. 19 — special authorisation for the next-higher category -/

structure PedidoAutorizacao19 where
  imprevisibilidadeJustificada : Bool
  categoriaImediatamenteSuperior : Bool
  informadoFamiliarizado : Bool
  semMaritimoHabilitadoDisponivel : Bool
  /-- n.º 3: the crewing authority finds qualification and experience sufficient and no danger. -/
  semPerigo : Bool
  funcaoComando : Bool
  forcaMaior : Bool
  inicio : Date
  /-- End of the period fixed in the despacho. -/
  fimDespacho : Date
  /-- End after an extension, if any. -/
  fimProrrogado : Option Date
  deriving Repr

/-- Source: DL 166/2019 [decreto] art. 19 n.os 1, 3–5 (vigor 1900-01-01). The authorisation may be granted for the
requested period: conditions of n.os 1 and 3; an extension of at most 12 months; for command, only in force majeure
and for at most 60 days in total. -/
def autorizacao19 (p : PedidoAutorizacao19) : Bool :=
  let base := p.imprevisibilidadeJustificada && p.categoriaImediatamenteSuperior && p.informadoFamiliarizado
    && p.semMaritimoHabilitadoDisponivel && p.semPerigo
  let fim := p.fimProrrogado.getD p.fimDespacho
  let prorrogOk := match p.fimProrrogado with
    | none => true
    | some f => decide (p.fimDespacho ≤ f) && decide (f ≤ addMonths p.fimDespacho 12)
  let comandoOk := !p.funcaoComando || (p.forcaMaior && decide (fim ≤ Date.addDays p.inicio 60))
  base && prorrogOk && comandoOk

/-! ## Art. 31, 36, 38 — certificates and revalidation -/

inductive Certificado
  | cozinheiro | motores350kW | gruasFlutuantes | radar | radiocomunicacoes
  | stcwCompetencia | stcwQualificacao | stcwDispensa
  deriving DecidableEq, Repr

/-- Source: DL 166/2019 [decreto] art. 31 n.os 4, 5 (vigor 1900-01-01). Validity in years: none for the
"certificados diversos" of n.º 4 a); for STCW / STCW-F certificates, the value fixed by the portaria of n.º 7
(parameter). -/
def validadeCertificado31 (validadePortaria : Certificado → Option Nat) : Certificado → Option Nat
  | .cozinheiro | .motores350kW | .gruasFlutuantes | .radar | .radiocomunicacoes => none
  | c => validadePortaria c

/-- Source: DL 166/2019 [decreto] art. 31 n.º 2 (vigor 1900-01-01). A certificate is issued after the required
professional experience is verified and the exam passed. -/
def emiteCertificado31 (experienciaVerificada exameAprovado : Bool) : Bool :=
  experienciaVerificada && exameAprovado

/-- Source: DL 166/2019 [decreto] art. 36 (vigor 1900-01-01). On a fishing vessel of 24 m or more, the seafarer must
hold STCW-F certificates of competence and qualification or documentary proof. -/
def conformeSTCWF36 (v : Embarcacao) (certificadosSTCWF provaDocumental : Bool) : Bool :=
  !ambitoSTCWF v || certificadosSTCWF || provaDocumental

/-- Source: DL 166/2019 [decreto] art. 38 n.os 1, 3, 6 (vigor 1900-01-01). An STCW (or STCW-F) holder may keep serving
on a seagoing ship on `t` if fitness and professional competence were last shown at most 5 years before; on tankers,
masters and officers must also have shown tanker competence at most 5 years before. -/
def podeContinuar38 (ultimaDemonstracao : Date) (petroleiro : Bool) (ultimaPetroleiro : Option Date)
    (t : Date) : Bool :=
  decide (t ≤ addYears ultimaDemonstracao 5) &&
    (!petroleiro || match ultimaPetroleiro with
      | none => false
      | some d => decide (t ≤ addYears d 5))

/-- Source: DL 166/2019 [decreto] art. 38 n.º 5 (vigor 1900-01-01). Certificates issued until 1 January 2017 are
compared with part A of the STCW Code. -/
def sujeitoComparacao38 (emissao : Date) : Bool := decide (emissao ≤ ⟨2017, 1, 1⟩)

/-! ## Art. 39 — certificates of dispensation -/

structure PedidoDispensa39 where
  navioDeMarOuPesca24 : Bool
  semPerigo : Bool
  /-- n.º 3: certified for the immediately lower functions. -/
  certificadoInferior : Bool
  /-- n.º 4: no certificate is required for the lower functions. -/
  inferiorSemCertificado : Bool
  /-- n.º 4: qualifications and experience accepted (after an assessment if no experience). -/
  qualificacoesAceites : Bool
  radiotecnico : Bool
  /-- n.º 2: sufficient qualifications and Radio Regulations conditions. -/
  condicoesRadio : Bool
  comandoOuChefeMaquinas : Bool
  forcaMaior : Bool
  inicio : Date
  fim : Date
  deriving Repr

/-- Source: DL 166/2019 [decreto] art. 39 n.os 1–5 (vigor 1900-01-01). A dispensation may be issued: at most 6
months, no danger, holder of the lower certificate (or n.º 4 path), radio conditions, and for master / skipper /
chief engineer only in force majeure and for at most 30 days. -/
def dispensa39 (p : PedidoDispensa39) : Bool :=
  p.navioDeMarOuPesca24 && p.semPerigo && decide (p.inicio ≤ p.fim) && decide (p.fim ≤ addMonths p.inicio 6)
    && (p.certificadoInferior || (p.inferiorSemCertificado && p.qualificacoesAceites))
    && (!p.radiotecnico || p.condicoesRadio)
    && (!p.comandoOuChefeMaquinas || (p.forcaMaior && decide (p.fim ≤ Date.addDays p.inicio 30)))

/-- A 45-day command in force majeure fits art. 19 (60 days) but not a dispensation under art. 39 (30 days). -/
theorem comando19_vs_dispensa39 :
    decide (Date.addDays ⟨2026, 1, 1⟩ 45 ≤ Date.addDays ⟨2026, 1, 1⟩ 60) = true ∧
    decide (Date.addDays ⟨2026, 1, 1⟩ 45 ≤ Date.addDays ⟨2026, 1, 1⟩ 30) = false := by decide

/-! ## Art. 42, 44, 51, 52, 57 — recognition -/

/-- Source: DL 166/2019 [decreto] art. 42 n.º 2 (vigor 1900-01-01). The authentication document is in force on `t`
iff the recognised certificate is in force (not expired, revoked, suspended or cancelled) and fewer than 5 years
have passed since its issue. -/
def autenticacaoValida42 (emissao : Date) (certificadoEmVigor : Bool) (t : Date) : Bool :=
  certificadoEmVigor && decide (emissao ≤ t) && decide (t < addYears emissao 5)

theorem autenticacao42_max_5_anos (e t : Date) (c : Bool) (h : addYears e 5 ≤ t) :
    autenticacaoValida42 e c t = false := by
  simp only [autenticacaoValida42, Bool.and_eq_false_iff, decide_eq_false_iff_not]
  right; intro h'; exact Nat.lt_irrefl _ (Nat.lt_of_lt_of_le h' h)

/-- Source: DL 166/2019 [decreto] art. 44 n.º 2 (vigor 1900-01-01). Deadline for the decision: 10 days from receipt. -/
def prazoDecisao44 (rececao : Date) : Date := Date.addDays rececao 10

/-- Source: DL 166/2019 [decreto] art. 44 n.os 1, 3, 4 (vigor 1900-01-01). The request is granted iff the seafarer
has the qualifications, the experience and meets the Portuguese requirements (age, fitness, sea time); granting
gives the right to work on national-flag ships and access to inscription. -/
def deferimento44 (qualificacoes experiencia requisitosPT : Bool) : Bool :=
  qualificacoes && experiencia && requisitosPT

/-- Source: DL 166/2019 [decreto] art. 51 n.os 1, 2 (vigor 1900-01-01). Conditional embarkation while an
authentication is pending: functions of the certificate, national flag, at most 90 days, not for radio officers or
operators on a seagoing ship. -/
def embarqueCondicionado51 (processoPendente funcoesDoCertificado bandeiraNacional radioEmNavioDeMar : Bool)
    (inicio fim : Date) : Bool :=
  processoPendente && funcoesDoCertificado && bandeiraNacional && !radioEmNavioDeMar
    && decide (inicio ≤ fim) && decide (fim ≤ Date.addDays inicio 90)

/-- Source: DL 166/2019 [decreto] art. 52 n.º 1 (vigor 1900-01-01). Also art. 57 n.º 1. Deadline for the decision on
recognition (EU and third-State certificates): 90 days from receipt. -/
def prazoDecisao52 (rececao : Date) : Date := Date.addDays rececao 90

/-- Source: DL 166/2019 [decreto] art. 52 n.º 2 (vigor 1900-01-01). Also art. 57 n.º 2. The request is refused (also)
when the issuing State's authority does not confirm the authenticity of the certificates. -/
def indeferido52 (outroFundamento autenticidadeConfirmada : Bool) : Bool :=
  outroFundamento || !autenticidadeConfirmada

/-- Conditional embarkation (90 days) lasts exactly as long as the decision period of art. 52 when both start on
receipt (example date). -/
theorem embarque51_cobre_prazo52 :
    embarqueCondicionado51 true true true false ⟨2026, 3, 1⟩ (prazoDecisao52 ⟨2026, 3, 1⟩) = true ∧
    embarqueCondicionado51 true true true false ⟨2026, 3, 1⟩ (Date.addDays (prazoDecisao52 ⟨2026, 3, 1⟩) 1)
      = false := by decide

/-! ## Art. 54 — third-State certificates -/

structure EstadoTerceiro where
  parteSTCW : Bool
  cumprimentoComprovadoOMI : Bool
  /-- The European Commission has taken a recognition decision on the State. -/
  decisaoComissao : Bool
  /-- The European Commission has confirmed the STCW requirements (n.º 4 c)). -/
  confirmacaoComissao : Bool
  /-- The maritime administration has confirmed the STCW requirements and anti-fraud measures (n.º 3 c)). -/
  confirmacaoAdministracao : Bool
  acordoBilateral : Bool
  compromissoEscrito : Bool
  /-- Date the maritime administration submitted the recognition request to the Commission. -/
  pedidoComissao : Option Date
  deriving Repr

/-- Source: DL 166/2019 [decreto] art. 54 n.º 3 (vigor 1900-01-01). Unilateral recognition on `t`: the request to the
Commission undecided after 18 months, and conditions a) to d) all met. -/
def reconhecimentoUnilateral54 (s : EstadoTerceiro) (t : Date) : Bool :=
  (match s.pedidoComissao with
    | none => false
    | some d => decide (addMonths d 18 ≤ t)) &&
  !s.decisaoComissao && s.parteSTCW && s.cumprimentoComprovadoOMI && s.confirmacaoAdministracao
    && s.compromissoEscrito

/-- Source: DL 166/2019 [decreto] art. 54 n.os 1, 3 (vigor 1900-01-01). A holder of STCW certificates of competence
(rules II, III, IV) or qualification (V/1-1, V/1-2) issued by `s` may be authorised to serve on a national-flag
ship: Commission recognition plus bilateral agreement, or unilateral recognition. -/
def autorizaCertificadosTerceiros54 (temCertificadosSTCW : Bool) (s : EstadoTerceiro) (t : Date) : Bool :=
  temCertificadosSTCW && ((s.decisaoComissao && s.acordoBilateral) || reconhecimentoUnilateral54 s t)

/-- Source: DL 166/2019 [decreto] art. 54 n.º 4 (vigor 1900-01-01). The agreement continues only while a), b) and c)
all hold (c) being the Commission's confirmation). -/
def acordoSubsiste54 (s : EstadoTerceiro) : Bool :=
  s.parteSTCW && s.cumprimentoComprovadoOMI && s.confirmacaoComissao

/-- Source: DL 166/2019 [decreto] art. 54 n.º 4 (vigor 1900-01-01). The agreements are reviewed at most every 5
years: a review is due by `ultimaMonitorizacao` + 5 years. -/
def monitorizacaoEmDia54 (ultimaMonitorizacao t : Date) : Bool :=
  decide (t ≤ addYears ultimaMonitorizacao 5)

/-- Finding 3: if the Commission confirms the STCW requirements only through its recognition decision, every
unilateral recognition fails the cessation test of n.º 4 at the moment it is made. -/
theorem reconhecimento_unilateral_cessa (s : EstadoTerceiro) (t : Date)
    (hu : reconhecimentoUnilateral54 s t = true)
    (hc : s.confirmacaoComissao = true → s.decisaoComissao = true) :
    acordoSubsiste54 s = false := by
  have hd : s.decisaoComissao = false := by
    cases h : s.decisaoComissao <;> simp_all [reconhecimentoUnilateral54]
  cases h2 : s.confirmacaoComissao
  · simp [acordoSubsiste54, h2]
  · exact absurd (hc h2) (by simp [hd])

/-! ## Art. 59 — inscription request -/

inductive Documento59
  | identificacao | autorizacaoRepresentante | certificadoMedico | habilitacao | reconhecimentoFormacao
  | segurancaBasica | residencia
  deriving DecidableEq, Repr

/-- Source: DL 166/2019 [decreto] art. 59 n.os 1, 2 (vigor 1900-01-01). Documents to attach to the single BMar request:
legal representative's authorisation only for under-18s, recognition of training only when applicable, residence
proof only for third-country nationals; documents already held by the administration are dispensed. -/
def documentosExigidos59 (idade : Nat) (reconhecimentoAplicavel terceiro : Bool)
    (naPosse : Documento59 → Bool) : List Documento59 :=
  let base : List Documento59 :=
    [.identificacao] ++ (if idade < 18 then [.autorizacaoRepresentante] else []) ++
    [.certificadoMedico, .habilitacao] ++ (if reconhecimentoAplicavel then [.reconhecimentoFormacao] else []) ++
    [.segurancaBasica] ++ (if terceiro then [.residencia] else [])
  base.filter (fun d => !naPosse d)

/-- Source: DL 166/2019 [decreto] art. 59 n.º 6 (vigor 1900-01-01). The local AMN bodies inscribe the seafarer within
10 days. -/
def prazoInscricao59 (pedido : Date) : Date := Date.addDays pedido 10

/-! ## Art. 60 — suspension of the right to work -/

/-- Source: DL 166/2019 [decreto] art. 60 n.º 1 (vigor 1900-01-01). Suspended when the seafarer has worked fewer than
12 months, consecutive or not, in the last 5 years. -/
def suspenso60 (mesesAtividadeUltimos5Anos : Nat) : Bool := decide (mesesAtividadeUltimos5Anos < 12)

/-- Source: DL 166/2019 [decreto] art. 60 n.º 2 (vigor 1900-01-01). A suspended seafarer may not exercise functions on
board. -/
def podeExercerABordo60 (suspenso : Bool) : Bool := !suspenso

structure Levantamento60 where
  apto : Bool
  abrangidoSTCW : Bool
  /-- n.º 3 a) i): competence under A-I/11 of the STCW Code. -/
  competenciaAI11 : Bool
  /-- n.º 3 a) ii): refresher / update training, when applicable. -/
  formacaoAtualizacao : Bool
  cursoReciclagem : Bool
  exameAptidao : Bool
  /-- n.º 3 b) iii): months in a lower category or above the minimum safe manning. -/
  mesesInferiorOuSupranumerario : Nat
  deriving Repr

/-- Source: DL 166/2019 [decreto] art. 60 n.os 3, 5 (vigor 1900-01-01). The suspension is lifted on request: fitness,
and for STCW (and STCW-F) seafarers a) i) and ii); otherwise one of b) i) to iii), iii) being at least one month. -/
def levantamento60 (l : Levantamento60) : Bool :=
  l.apto && (if l.abrangidoSTCW then l.competenciaAI11 && l.formacaoAtualizacao
    else l.cursoReciclagem || l.exameAptidao || decide (1 ≤ l.mesesInferiorOuSupranumerario))

/-- Finding 2 (first reading): if the b) iii) month must be served during the suspension, a seafarer who obeys
n.º 2 (no service on board, hence zero such months) can lift the suspension only through b) i) or ii). -/
theorem levantamento_biii_inalcancavel (l : Levantamento60) (hs : l.abrangidoSTCW = false)
    (hcumpre : podeExercerABordo60 true = false → l.mesesInferiorOuSupranumerario = 0) :
    levantamento60 l = (l.apto && (l.cursoReciclagem || l.exameAptidao)) := by
  have h0 := hcumpre rfl
  simp [levantamento60, hs, h0]

/-- Finding 2 (second reading): if a past month counts, a non-STCW seafarer with only one month of activity in five
years (in a lower category) is suspended and can have the suspension lifted at once without retraining. -/
theorem levantamento_biii_imediato :
    suspenso60 1 = true ∧
    levantamento60 ⟨true, false, false, false, false, false, 1⟩ = true := by decide

/-- A seafarer who is not suspended under art. 60 has at least the 12 months in 5 years that art. 17 n.º 2 b) asks
for a different category (if the activity was in that category). -/
theorem nao_suspenso_cumpre_17 (m : Nat) (h : suspenso60 m = false) :
    podeExercerFuncoes17 .outra true m = true := by
  simp [suspenso60, podeExercerFuncoes17] at *; omega

/-! ## Art. 63 — DMar -/

/-- Source: DL 166/2019 [decreto] art. 63 n.º 2 (vigor 1900-01-01). The DMar is valid for 10 years from issue. -/
def dmarValido63 (emissao t : Date) : Bool := decide (emissao ≤ t) && decide (t < addYears emissao 10)

/-! ## Art. 68 — nationality of the crew -/

structure Tripulacao68 where
  total : Nat
  /-- Crew members not of Portuguese, EU, EEE or CPLP nationality. -/
  outrosPaises : Nat
  /-- The master / skipper is of a n.º 1 nationality. -/
  comandanteN1 : Bool
  pesca : Bool
  casoExcecionalJustificado : Bool
  /-- n.º 3: limit fixed by agreement with the third State (milli-percent), if any. -/
  limiteAcordo : Option Rate
  deriving Repr

/-- Source: DL 166/2019 [decreto] art. 68 n.os 1–4 (vigor 2025-03-25). The crew of a national-flag ship complies with
the nationality rule: master of a n.º 1 nationality; others within 40 % of the crew on board (save justified
exceptional cases), or for fishing vessels within the agreed limit (none agreed: n.º 2 applies). -/
def nacionalidadeConforme68 (c : Tripulacao68) : Bool :=
  c.comandanteN1 &&
    (match c.pesca, c.limiteAcordo with
      | true, some lim => decide (100000 * (c.outrosPaises : Int) ≤ lim * c.total)
      | _, _ => c.casoExcecionalJustificado || decide (100 * c.outrosPaises ≤ 40 * c.total))

/-- The master can never be covered by the 40 % cap or an exceptional case (n.º 4). -/
theorem comandante68_sempre_n1 (c : Tripulacao68) (h : c.comandanteN1 = false) :
    nacionalidadeConforme68 c = false := by
  simp [nacionalidadeConforme68, h]

/-- Small crews: on a crew of 2, one foreign seafarer (50 %) already exceeds the cap; on a crew of 5, two (40 %) fit. -/
theorem cap68_tripulacoes_pequenas :
    nacionalidadeConforme68 ⟨2, 1, true, false, false, none⟩ = false ∧
    nacionalidadeConforme68 ⟨5, 2, true, false, false, none⟩ = true := by decide

/-! ## Art. 70 — crew list -/

/-- Source: DL 166/2019 [decreto] art. 70 n.º 5 (vigor 1900-01-01). A vessel may operate only with the crew list on
board, except unpropelled commercial vessels under tow. -/
def podeOperar70 (rolABordo semPropulsao registoComercio aReboque : Bool) : Bool :=
  rolABordo || (semPropulsao && registoComercio && aReboque)

/-- Source: DL 166/2019 [decreto] art. 70 n.º 6 (vigor 1900-01-01). The validity indicated in the crew list is, as a
rule, at most one year (`excecao`: the departure from the rule). -/
def validadeRolConforme70 (emissao fim : Date) (excecao : Bool) : Bool :=
  excecao || decide (fim ≤ addYears emissao 1)

/-! ## Art. 75 — alcohol -/

/-- Source: DL 166/2019 [decreto] art. 75 n.º 2 (vigor 1900-01-01). Under the influence by blood alcohol: at least
0,05 % (= 500 mg/l). -/
def sobInfluenciaSangue (sangueMgL : Nat) : Bool := decide (500 ≤ sangueMgL)

/-- Source: DL 166/2019 [decreto] art. 75 n.º 2 (vigor 1900-01-01). Under the influence by breath alcohol: at least
0,25 mg/l (= 250 µg/l). -/
def sobInfluenciaAr (arUgL : Nat) : Bool := decide (250 ≤ arUgL)

/-- Source: DL 166/2019 [decreto] art. 75 n.º 3 (vigor 1900-01-01). Breath value converted into blood alcohol:
1 mg/l of breath = 2,3 g/l of blood, i.e. mg/l of blood = 2,3 · µg/l of breath (scaled by 10). -/
def sangueConvertidoX10 (arUgL : Nat) : Nat := 23 * arUgL

/-- Breath reading converted under n.º 3 and tested against the blood threshold. -/
def sobInfluenciaArConvertido (arUgL : Nat) : Bool := decide (5000 ≤ sangueConvertidoX10 arUgL)

/-- Finding 1: from 218 to 249 µg/l the two tests of n.º 2 disagree once n.º 3 is applied; outside that band they
agree. -/
theorem alcool_leituras_divergem (a : Nat) :
    (sobInfluenciaAr a ≠ sobInfluenciaArConvertido a) ↔ (218 ≤ a ∧ a < 250) := by
  simp only [sobInfluenciaAr, sobInfluenciaArConvertido, sangueConvertidoX10]
  by_cases h1 : 250 ≤ a <;> by_cases h2 : 5000 ≤ 23 * a <;> simp [h1, h2] <;> omega

/-- Source: DL 166/2019 [decreto] art. 75 n.os 1, 2, 4, 5 (vigor 1900-01-01). The seafarer must be suspended at once
from his functions: on a national-flag ship or in national waters, and under the influence of alcohol (either
test) or of psychotropic substances (medical / expert report). -/
def suspensaoImediata75 (ambito : Bool) (sangueMgL : Option Nat) (arUgL : Option Nat)
    (relatorioPsicotropicos : Bool) : Bool :=
  ambito && ((sangueMgL.map sobInfluenciaSangue).getD false || (arUgL.map sobInfluenciaAr).getD false
    || relatorioPsicotropicos)

/-! ## Art. 82 — fees -/

/-- Source: DL 166/2019 [decreto] art. 82 n.º 2 (vigor 1900-01-01). Shares (milli-percent): administração marítima
87,5 %, Fundo Azul 10 %, GAMA 2,5 %. -/
def quotas82 : List Rate := [87500, 10000, 2500]

/-- Source: DL 166/2019 [decreto] art. 82 n.os 2, 3 (vigor 1900-01-01). Amounts of a fee of `total` cents for each
beneficiary (floor), same split for AMN fees. -/
def repartição82 (total : Cents) : List Cents := quotas82.map (fun r => total * r / 100000)

theorem repartição82_soma : quotas82.foldl (· + ·) 0 = 100000 := by decide

theorem repartição82_exemplo : repartição82 10000 = [8750, 1000, 250] := by decide

end Law.Acts.DL_166_2019.P013
