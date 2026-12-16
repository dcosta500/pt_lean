import Law.Common
import Law.Civil.GeralObrigacoes

/-!
# DL 168/1994 (batch 013): Vasco da Gama bridge concession — interim phase and bases XI to XLVI

Formalized (24). Decree: arts. 4, 5, 8, 10, 11, 12. Annex I (bases da concessão): XI, XII, XV, XVI, XVII,
XVIII, XIX, XX, XXVI, XXVII, XXX, XXXIII, XXXIV, XXXVI, XXXVII, XLIV, XLV, XLVI. None triaged.

Most decree articles and bases XLIV to XLVI fix calendar dates of 1994 to 1996 and are spent today; they are
formalized as the rules they were (fixed deadlines with their consequences).

## Units and time
* Money is in escudos (`Escudos := Int`, whole escudos; the text writes `2000000000$00`).
* Shares are milli-percent (`Rate`, 51 % = `51000`).
* Fixed calendar deadlines are `Law.Date`. Periods in days are counted on a day index (`Nat`, day 0 = the day of
  the triggering event, which is not counted). Periods in "dias úteis" are counted on a business-day index
  (`Nat`), since the calendar of holidays is not in the text. Periods in months and years use
  `Law.Civil.GeralObrigacoes.addMonths` / `addYears` (art. 279 c) CC).
* Judgments ("aceitáveis para o interesse público", "permita recuperar o atraso", "adequadas") are `Bool` inputs.

## Readings chosen
* Art. 4 n.º 2: "interrompe o prazo … retomando-se a sua contagem … acrescido um período igual a metade do tempo
  decorrido". Two readings (`Contagem`): `.retoma` (the count resumes: remaining 120 − e, plus e/2) and
  `.reinicia` (interruption in the civil-law sense: a fresh 120, plus e/2). Half of an odd number of days is floored
  (the text does not round). One request for alteration is modelled; each further one repeats the step.
  `retoma_menos_prazo_se_pedido_tardio`: under `.retoma` a later request leaves the concessionária *less* time;
  `leituras_diferem`: the readings differ by exactly `e` days.
* Art. 11 n.º 3, read literally, excludes from indemnity only the expenses incurred up to 30 June 1994; later
  budgeted expenses remain indemnifiable under n.º 2 even when the failure is imputable to the concessionária
  (`imputavel_ainda_recebe_pos_junho`). This is the wording, plausibly intended (it is not reported as a finding).
* Art. 12 n.º 2 has no time limit, unlike n.º 1 (`rescisao_n2_sem_prazo`); after the second contract the interim
  agreement has no object, so this is a note, not a finding.
* Base XII n.º 2: the 33-year cap is `addYears start 33`; the earlier of the two ends governs.
* Base XV: "acções necessárias para assegurar o controlo" = a sale after which the members no longer have control.
* Base XVII n.º 2 states no sanction of nullity (n.º 1 and base XVIII n.º 1 do); `alteracaoParassocialAutorizada`
  only says whether the authorisation was obtained.
* Base XIX n.º 3: in the last five years, prior notice (≥ 30 days) replaces the after-the-fact notice of n.º 2.
  The start of the last five years is computed from the projected end (base XX h)). Receipt is taken to be the
  day of communication.
* Base XXX n.º 1: "escala não inferior a 1:2000" = denominator at most 2000.
* Base XXXVI n.º 3: "25 % do valor global" is read as a minimum.
* Base XLV n.º 2: "até três meses antes da data referida no n.º 1 da base anterior" = 1 October 1995.

## Findings
None.

## Left out
Content of the acordo intercalar, the caderno de encargos, the base case and anexo II (monthly budgets: the
eligible expenses are an input). Base XX a), d), e), f), g), i) (immediate, semestral or on-demand / prompt information, judgment). Base XXXVI
n.os 2, 4, 5 and base XXXVII n.os 2, 3, 5 (qualitative). Base XLV n.º 3 equivalence of conditions (input).
-/

namespace Law.Acts.DL_168_1994.P013
open Law Law.Date Law.Civil.GeralObrigacoes

/-- Escudos (whole units). -/
abbrev Escudos := Int

/-! ## Decree art. 4 — EIA -/

/-- Source: DL 168/1994 [decreto] art. 4 n.º 1 (vigor 1900-01-01). Deadline to submit the EIA. -/
def eiaPrazoSubmissao : Date := ⟨1994, 6, 30⟩

/-- Source: DL 168/1994 [decreto] art. 4 n.º 1 (vigor 1900-01-01). Tacit approval period, in days. -/
def eiaDiasTacito : Nat := 120

/-- Source: DL 168/1994 [decreto] art. 4 n.º 1 (vigor 1900-01-01). Submitted on time. -/
def eiaNoPrazo (submissao : Date) : Bool := decide (submissao ≤ eiaPrazoSubmissao)

/-- The two readings of art. 4 n.º 2. -/
inductive Contagem | retoma | reinicia
  deriving DecidableEq, Repr

/-- Source: DL 168/1994 [decreto] art. 4 n.º 2 (vigor 1900-01-01). Days of approval period still to run after the
concedente approves the altered EIA, when the alteration was requested `e` days after submission. -/
def diasRestantes (c : Contagem) (e : Nat) : Nat :=
  match c with
  | .retoma => (eiaDiasTacito - e) + e / 2
  | .reinicia => eiaDiasTacito + e / 2

/-- One EIA procedure. -/
structure ProcessoEIA where
  submissao : Date
  /-- an express decision was given before the tacit approval date -/
  decisaoExpressa : Bool
  /-- alteration requested `e` days after submission, altered EIA approved on the given date -/
  alteracao : Option (Nat × Date)

/-- Source: DL 168/1994 [decreto] art. 4 n.os 1 e 2 (vigor 1900-01-01). Date of tacit approval, if any. A request
made after the 120 days comes too late: tacit approval had already occurred. -/
def aprovacaoTacita (c : Contagem) (p : ProcessoEIA) : Option Date :=
  if p.decisaoExpressa then none else
  match p.alteracao with
  | none => some (addDays p.submissao eiaDiasTacito)
  | some (e, aprovAlt) =>
      if e < eiaDiasTacito then some (addDays aprovAlt (diasRestantes c e))
      else some (addDays p.submissao eiaDiasTacito)

theorem retoma_le_120 (e : Nat) (h : e ≤ 120) : diasRestantes .retoma e ≤ eiaDiasTacito := by
  simp only [diasRestantes, eiaDiasTacito]; omega

theorem reinicia_ge_120 (e : Nat) : eiaDiasTacito ≤ diasRestantes .reinicia e := by
  simp only [diasRestantes, eiaDiasTacito]; omega

/-- Under the "resume" reading, the later the concedente asks for an alteration, the less time remains. -/
theorem retoma_menos_prazo_se_pedido_tardio (e₁ e₂ : Nat) (h : e₁ ≤ e₂) (h2 : e₂ ≤ 120) :
    diasRestantes .retoma e₂ ≤ diasRestantes .retoma e₁ := by
  simp only [diasRestantes, eiaDiasTacito]; omega

theorem leituras_diferem (e : Nat) (h : e ≤ 120) :
    diasRestantes .reinicia e = diasRestantes .retoma e + e := by
  simp only [diasRestantes, eiaDiasTacito]; omega

/-! ## Decree art. 5 — EIA documents -/

/-- The three documents of art. 5. -/
inductive DocEIA | progressoAB | progressoCD | planoSalinas
  deriving DecidableEq, Repr

/-- Source: DL 168/1994 [decreto] art. 5 a) b) c) (vigor 1900-01-01). Deadline of each EIA document. -/
def prazoDocEIA : DocEIA → Date
  | .progressoAB => ⟨1994, 5, 20⟩
  | .progressoCD => ⟨1994, 6, 14⟩
  | .planoSalinas => ⟨1994, 6, 14⟩

/-- Every interim document is due before the EIA itself (art. 4 n.º 1). -/
theorem docs_antes_do_eia (d : DocEIA) : prazoDocEIA d < eiaPrazoSubmissao := by
  cases d <;> decide

/-! ## Decree art. 8 — conditions of the second contract -/

/-- Conditions of art. 8 a) to f), plus those of the interim agreement. -/
structure CondicoesArt8 where
  subsidioUE : Bool
  financiamentoBEI : Bool
  eiaAprovado : Bool
  caucaoConstituida : Bool
  promessaCumprida : Bool
  semCausaSequestroRescisao : Bool
  outrasAcordoIntercalar : Bool

/-- Source: DL 168/1994 [decreto] art. 8 (vigor 1900-01-01). Deadline for the conditions. -/
def prazoArt8 : Date := ⟨1995, 1, 31⟩

/-- Source: DL 168/1994 [decreto] art. 8 a)-f) (vigor 1900-01-01). All conditions verified cumulatively. -/
def condicoesArt8 (c : CondicoesArt8) : Bool :=
  c.subsidioUE && c.financiamentoBEI && c.eiaAprovado && c.caucaoConstituida && c.promessaCumprida &&
  c.semCausaSequestroRescisao && c.outrasAcordoIntercalar

/-- Source: DL 168/1994 [decreto] art. 8 (vigor 1900-01-01). The second contract may be concluded: all conditions
verified, the last of them by 31 January 1995. -/
def segundoContratoPossivel (c : CondicoesArt8) (verificadasEm : Date) : Bool :=
  condicoesArt8 c && decide (verificadasEm ≤ prazoArt8)

/-- An EIA submitted on the last day and never altered is tacitly approved well before the art. 8 deadline. -/
theorem eia_tacito_antes_art8 :
    aprovacaoTacita .retoma ⟨eiaPrazoSubmissao, false, none⟩ = some ⟨1994, 10, 28⟩ ∧
    (⟨1994, 10, 28⟩ : Date) ≤ prazoArt8 := by decide +kernel

/-! ## Decree art. 10 — caução -/

/-- Source: DL 168/1994 [decreto] art. 10 (vigor 1900-01-01). Date of reinforcement of the caução. -/
def dataReforcoCaucao : Date := ⟨1994, 7, 1⟩

/-- Source: DL 168/1994 [decreto] art. 10 (vigor 1900-01-01). Total caução after reinforcement. -/
def caucaoReforcada : Escudos := 2000000000

/-- Source: DL 168/1994 [decreto] art. 10 (vigor 1900-01-01). Date until which the tender caução is extended. -/
def caucaoProrrogadaAte : Date := ⟨1995, 1, 31⟩

/-- Source: DL 168/1994 [decreto] art. 10 (vigor 1900-01-01). Minimum caução required on day `d` (the tender
caução is an input), and none after the extension ends. -/
def caucaoExigida (caucaoConcurso : Escudos) (d : Date) : Escudos :=
  if caucaoProrrogadaAte < d then 0
  else if dataReforcoCaucao ≤ d then caucaoReforcada else caucaoConcurso

/-! ## Decree arts. 11 and 12 — costs, indemnity, rescission -/

/-- Source: DL 168/1994 [decreto] art. 11 n.º 2 (vigor 1900-01-01). Global ceiling of the indemnity. -/
def tetoIndemnizacao : Escudos := 30024413000

/-- Source: DL 168/1994 [decreto] art. 11 n.º 3 (vigor 1900-01-01). Cut-off date of the excluded expenses. -/
def corteDespesas : Date := ⟨1994, 6, 30⟩

/-- Expenses incurred under the monthly budgets of anexo II, split at 30 June 1994. -/
structure Despesas where
  ateCorte : Escudos
  aposCorte : Escudos

/-- Source: DL 168/1994 [decreto] art. 11 n.os 2 e 3 (vigor 1900-01-01). Indemnity due when the second contract is
not concluded: all budgeted expenses, capped; if imputable to the concessionária, nothing for expenses up to
30 June 1994. -/
def indemnizacao (imputavel : Bool) (e : Despesas) : Escudos :=
  let base := if imputavel then e.aposCorte else e.ateCorte + e.aposCorte
  min base tetoIndemnizacao

/-- Source: DL 168/1994 [decreto] art. 11 n.os 3 e 4 (vigor 1900-01-01). Consequences other than money: the
caução may be executed only if imputable; intellectual property passes to the concedente in both cases. -/
def podeExecutarCaucao (imputavel : Bool) : Bool := imputavel
/-- Source: DL 168/1994 [decreto] art. 11 n.º 4 (vigor 1900-01-01). IP transfers in the cases of n.os 2 and 3. -/
def transmitePropriedadeIntelectual (_imputavel : Bool) : Bool := true

theorem indemnizacao_le_teto (i : Bool) (e : Despesas) : indemnizacao i e ≤ tetoIndemnizacao := by
  unfold indemnizacao; exact Int.min_le_right _ _

theorem imputavel_le (e : Despesas) (h : 0 ≤ e.ateCorte) :
    indemnizacao true e ≤ indemnizacao false e := by
  simp only [indemnizacao, if_true, Bool.false_eq_true, if_false]
  simp only [Int.min_def, Escudos] at *; split <;> split <;> omega

/-- Read literally, n.º 3 leaves the post-June expenses indemnifiable even when the concessionária is at fault. -/
theorem imputavel_ainda_recebe_pos_junho :
    indemnizacao true ⟨1000, 500⟩ = 500 := by decide

/-- Source: DL 168/1994 [decreto] art. 12 n.os 1 e 2 (vigor 1900-01-01). The concedente may rescind the interim
agreement on day `d`: impossibility of an art. 8 condition becomes certain (until 31 Jan 1995), or bank
negotiations unacceptable to the public interest (no time limit stated). -/
def podeRescindir (d : Date) (impossibilidadeCerta negociacoesInaceitaveis : Bool) : Bool :=
  (impossibilidadeCerta && decide (d ≤ prazoArt8)) || negociacoesInaceitaveis

/-- Source: DL 168/1994 [decreto] art. 12 n.º 3 (vigor 1900-01-01). Indemnity on rescission: art. 11 n.º 2 or 3. -/
def indemnizacaoRescisao (imputavel : Bool) (e : Despesas) : Escudos := indemnizacao imputavel e

theorem rescisao_n2_sem_prazo : podeRescindir ⟨2000, 1, 1⟩ false true = true ∧
    podeRescindir ⟨1995, 2, 1⟩ true false = false := by decide

/-! ## Base XI — preference right on other assets -/

/-- One intended alienation of assets under base XI. -/
structure Alienacao where
  /-- preference exercised on business day `k` after receipt of the communication -/
  exercidoEm : Option Nat
  parcial : Bool
  declaracaoGenerica : Bool
  nasCondicoesComunicadas : Bool

/-- Source: DL 168/1994 [anexo] art. Base XI n.º 2 b) (vigor 1900-01-01). Business days to exercise preference. -/
def diasPreferencia : Nat := 10

/-- Source: DL 168/1994 [anexo] art. Base XI n.º 2 b) (vigor 1900-01-01). Preference validly exercised. -/
def preferenciaExercida (a : Alienacao) : Bool :=
  match a.exercidoEm with
  | some k => decide (k ≤ diasPreferencia)
  | none => false

/-- Source: DL 168/1994 [anexo] art. Base XI n.os 2 c) d) e 3 (vigor 1900-01-01). The concessionária may sell to the
third party (for partial exercise: the remaining assets): generic waiver for the category, or no valid exercise and
the sale on the communicated terms, or partial exercise. -/
def podeAlienarATerceiro (a : Alienacao) : Bool :=
  a.declaracaoGenerica || (!preferenciaExercida a && a.nasCondicoesComunicadas) ||
  (preferenciaExercida a && a.parcial)

theorem preferencia_tardia_e_renuncia (k : Nat) (h : 10 < k) :
    podeAlienarATerceiro ⟨some k, false, false, true⟩ = true := by
  simp [podeAlienarATerceiro, preferenciaExercida, diasPreferencia]; omega

/-! ## Base XII — duration -/

/-- Source: DL 168/1994 [anexo] art. Base XII n.º 1 b) (vigor 1900-01-01). Cumulative traffic threshold (vehicles). -/
def limiarTrafego : Nat := 2250000000

/-- Source: DL 168/1994 [anexo] art. Base XII n.º 2 (vigor 1900-01-01). Maximum duration in years. -/
def anosMaximos : Nat := 33

/-- Source: DL 168/1994 [anexo] art. Base XII n.º 1 (vigor 1900-01-01). Both end conditions met. -/
def condicoesTermo (emprestimosPagos : Bool) (trafegoAcumulado : Nat) : Bool :=
  emprestimosPagos && decide (limiarTrafego ≤ trafegoAcumulado)

/-- Last day of the month following that of `t`. -/
def ultimoDiaMesSeguinte (t : Date) : Date :=
  let n := monthIndex t + 1
  ⟨n / 12, n % 12 + 1, daysInMonth (n / 12) (n % 12 + 1)⟩

/-- Source: DL 168/1994 [anexo] art. Base XII n.os 1 e 2 (vigor 1900-01-01). End of the concession: last day of the
month after the conditions are met, never after the 33rd anniversary of the second contract. -/
def termoConcessao (inicio : Date) (condicoesEm : Option Date) : Date :=
  match condicoesEm with
  | none => addYears inicio anosMaximos
  | some d => if ultimoDiaMesSeguinte d ≤ addYears inicio anosMaximos then ultimoDiaMesSeguinte d
      else addYears inicio anosMaximos

theorem termo_le_33 (inicio : Date) (c : Option Date) :
    termoConcessao inicio c ≤ addYears inicio anosMaximos := by
  unfold termoConcessao
  split
  · exact Nat.le_refl _
  · split
    · assumption
    · exact Nat.le_refl _

/-- Month granularity: meeting the conditions on the 1st or the 31st of the same month gives the same end. -/
theorem termo_mesmo_mes :
    termoConcessao ⟨1998, 3, 25⟩ (some ⟨2015, 1, 1⟩) = termoConcessao ⟨1998, 3, 25⟩ (some ⟨2015, 1, 31⟩) ∧
    termoConcessao ⟨1998, 3, 25⟩ (some ⟨2015, 1, 1⟩) = ⟨2015, 2, 28⟩ := by decide

/-! ## Bases XV to XVIII — shareholding -/

/-- Source: DL 168/1994 [anexo] art. Base XV n.º 2 (vigor 1900-01-01). Minimum voting capital for control. -/
def limiarControlo : Rate := 51000

/-- Source: DL 168/1994 [anexo] art. Base XV n.º 2 (vigor 1900-01-01). Control: ≥ 51 % of voting capital and
effective capacity to appoint the board majority. -/
def temControlo (capitalVoto : Rate) (designaMaioria : Bool) : Bool :=
  decide (limiarControlo ≤ capitalVoto) && designaMaioria

/-- Source: DL 168/1994 [anexo] art. Base XV n.os 1 e 3 (vigor 1900-01-01). A sale of shares by the members to third
parties is null when it takes away the members' control. -/
def alienacaoNula (antes depois : Rate) (designaAntes designaDepois : Bool) : Bool :=
  temControlo antes designaAntes && !temControlo depois designaDepois

theorem nula_so_abaixo_51 (a d : Rate) (da dd : Bool) (h : alienacaoNula a d da dd = true) :
    d < 51000 ∨ dd = false := by
  unfold alienacaoNula temControlo limiarControlo at h
  cases dd <;> simp_all <;> omega

/-- Source: DL 168/1994 [anexo] art. Base XVI n.º 1 (vigor 1994-06-30). Share capital, supplementary capital and
shareholder loans to be provided. -/
def capitalSocial : Escudos := 5000000000
/-- Source: DL 168/1994 [anexo] art. Base XVI n.º 1 (vigor 1994-06-30). Supplementary capital contributions. -/
def prestacoesSuplementares : Escudos := 7000000000
/-- Source: DL 168/1994 [anexo] art. Base XVI n.º 1 (vigor 1994-06-30). Shareholder loans. -/
def suprimentos : Escudos := 1200000000

/-- Source: DL 168/1994 [anexo] art. Base XVI n.º 1 (vigor 1994-06-30). Funding commitments met. -/
def capitalCumprido (capital prestacoes supr : Escudos) : Bool :=
  decide (capitalSocial ≤ capital) && decide (prestacoesSuplementares ≤ prestacoes) &&
  decide (suprimentos ≤ supr)

/-- Source: DL 168/1994 [anexo] art. Base XVI n.º 3 (vigor 1994-06-30), Base XVII n.º 3 (vigor 1900-01-01),
Base XVIII n.º 1 (vigor 1900-01-01). Business days for tacit consent. -/
def diasTacitoConsentimento : Nat := 20

/-- Consent granted, expressly or tacitly: not refused within 20 business days (`recusaEm` = business day of refusal). -/
def consentimento (expresso : Bool) (recusaEm : Option Nat) : Bool :=
  expresso || match recusaEm with
    | none => true
    | some k => decide (diasTacitoConsentimento < k)

/-- Source: DL 168/1994 [anexo] art. Base XVI n.º 3 (vigor 1994-06-30). Capital reduction lawful. -/
def reducaoCapitalLicita (expresso : Bool) (recusaEm : Option Nat) : Bool := consentimento expresso recusaEm

/-- Source: DL 168/1994 [anexo] art. Base XVI n.º 4 (vigor 1994-06-30), Base XVII n.º 1 (vigor 1900-01-01),
Base XVIII n.º 3 (vigor 1900-01-01). The six-year window after the second contract enters into force. -/
def nosSeisAnos (inicio d : Date) : Bool := decide (inicio ≤ d) && decide (d ≤ addYears inicio 6)

/-- Source: DL 168/1994 [anexo] art. Base XVI n.º 4 (vigor 1994-06-30). Control shares must be registered shares. -/
def accoesNominativasObrigatorias (inicio d : Date) (necessariaControlo : Bool) : Bool :=
  necessariaControlo && nosSeisAnos inicio d

/-- Source: DL 168/1994 [anexo] art. Base XVII n.os 1 e 3 (vigor 1900-01-01). Amendment of the articles of
association valid (null without prior authorisation in the six-year window). -/
def alteracaoEstatutosValida (inicio d : Date) (expresso : Bool) (recusaEm : Option Nat) : Bool :=
  !nosSeisAnos inicio d || consentimento expresso recusaEm

/-- Source: DL 168/1994 [anexo] art. Base XVII n.os 2 e 3 (vigor 1900-01-01). Shareholders' agreement amendment
authorised (needed only for amendments touching control, within the window). -/
def alteracaoParassocialAutorizada (inicio d : Date) (afetaControlo expresso : Bool) (recusaEm : Option Nat) :
    Bool :=
  !(nosSeisAnos inicio d && afetaControlo) || consentimento expresso recusaEm

/-- Source: DL 168/1994 [anexo] art. Base XVIII n.os 1 e 3 (vigor 1900-01-01). Encumbrance of members' shares valid:
outside the window, in favour of the financing banks, or authorised. -/
def oneracaoValida (inicio d : Date) (aBancos expresso : Bool) (recusaEm : Option Nat) : Bool :=
  !nosSeisAnos inicio d || aBancos || consentimento expresso recusaEm

/-- Source: DL 168/1994 [anexo] art. Base XVIII n.º 2 (vigor 1900-01-01). Days to communicate a bank encumbrance;
`diaComunicacao` counted from the encumbrance. -/
def comunicacaoBancosNoPrazo (diaComunicacao : Nat) : Bool := decide (diaComunicacao ≤ 30)

theorem recusa_no_dia_20_impede : consentimento false (some 20) = false ∧
    consentimento false (some 21) = true := by decide

/-! ## Base XIX — alienation of concession assets -/

/-- Start of the last five years before the projected end (same day five years earlier, clamped). -/
def inicioUltimosCincoAnos (fim : Date) : Date := ⟨fim.y - 5, fim.m, min fim.d (daysInMonth (fim.y - 5) fim.m)⟩

/-- Source: DL 168/1994 [anexo] art. Base XIX n.os 1 a 3 (vigor 1900-01-01). Alienation of base X assets lawful.
Day indices: `comunicacao` and `negocio` are days on one scale; `oposicaoEm` days after receipt. -/
def alienacaoBaseXLicita (ultimosCinco substituicaoImediata : Bool) (comunicacao negocio : Nat)
    (oposicaoEm : Option Nat) : Bool :=
  substituicaoImediata &&
  if ultimosCinco then
    decide (comunicacao + 30 ≤ negocio) &&
      (match oposicaoEm with | some k => decide (10 < k) | none => true)
  else decide (comunicacao ≤ negocio + 30)

/-- The opposition window always closes before the earliest lawful date of the deal. -/
theorem oposicao_antes_do_negocio (c n : Nat) (h : alienacaoBaseXLicita true true c n none = true) :
    c + 10 < n := by
  simp [alienacaoBaseXLicita] at h; omega

/-! ## Base XX — information deadlines -/

/-- Source: DL 168/1994 [anexo] art. Base XX b) (vigor 1900-01-01). Audited first-semester report of year `y`. -/
def prazoRelatorioSemestral (y : Nat) : Date := ⟨y, 9, 30⟩

/-- Source: DL 168/1994 [anexo] art. Base XX c) (vigor 1900-01-01). Annual accounts of year `y` due 31 May of y+1. -/
def prazoContasAnuais (y : Nat) : Date := ⟨y + 1, 5, 31⟩

/-- Source: DL 168/1994 [anexo] art. Base XX h) (vigor 1900-01-01). Updated projections: three months after the
end of each civil semester (semester 1 ends 30 June, semester 2 ends 31 December). -/
def prazoProjecoes (y : Nat) (segundoSemestre : Bool) : Date :=
  if segundoSemestre then addMonths ⟨y, 12, 31⟩ 3 else addMonths ⟨y, 6, 30⟩ 3

theorem projecoes_s1_coincide_semestral (y : Nat) : prazoProjecoes y false = prazoRelatorioSemestral y := by
  simp only [prazoProjecoes, prazoRelatorioSemestral, addMonths, monthIndex, Bool.false_eq_true, if_false]
  have h1 : (y * 12 + (6 - 1) + 3) / 12 = y := by omega
  have h2 : (y * 12 + (6 - 1) + 3) % 12 + 1 = 9 := by omega
  rw [h1, h2]; rfl

theorem projecoes_s2 (y : Nat) : prazoProjecoes y true = ⟨y + 1, 3, 31⟩ := by
  simp only [prazoProjecoes, addMonths, monthIndex, if_true]
  have h1 : (y * 12 + (12 - 1) + 3) / 12 = y + 1 := by omega
  have h2 : (y * 12 + (12 - 1) + 3) % 12 + 1 = 3 := by omega
  rw [h1, h2]; rfl

/-! ## Base XXVI — expropriations and the Sacavém land -/

/-- Parties of the concession. -/
inductive Parte | concedente | concessionaria
  deriving DecidableEq, Repr

/-- Source: DL 168/1994 [anexo] art. Base XXVI n.os 1 e 2 (vigor 1994-06-30). Who carries out and pays for the
expropriations of the new crossing (including indemnities, servitudes and rehousing). -/
def suportaExpropriacoes : Parte := .concessionaria

/-- Source: DL 168/1994 [anexo] art. Base XXVI n.os 3 e 4 (vigor 1994-06-30). End of the 2nd quarter of 1995. -/
def fimSegundoTrimestre1995 : Date := ⟨1995, 6, 30⟩

/-- Source: DL 168/1994 [anexo] art. Base XXVI n.º 4 (vigor 1994-06-30). On day `d` the concessionária may invoke
base XCVI (financial rebalancing): the Sacavém land was not delivered free and vacant by 30 June 1995. -/
def podeInvocarXCVI (entrega : Option Date) (d : Date) : Bool :=
  decide (fimSegundoTrimestre1995 < d) &&
  match entrega with
  | none => true
  | some e => decide (fimSegundoTrimestre1995 < e)

/-! ## Base XXVII — declaration of public utility -/

/-- Source: DL 168/1994 [anexo] art. Base XXVII n.º 1 (vigor 1900-01-01). Last day (day index) for the MOPTC act
with the urgent DUP, counted from the concessionária's complete documentation. -/
def prazoDUP (apresentacao : Nat) : Nat := apresentacao + 45

/-- Source: DL 168/1994 [anexo] art. Base XXVII n.º 3 (vigor 1900-01-01). Expropriations to preserve third-party
rights (networks, roads, services) are of public utility and urgent by law. -/
def utilidadePublicaUrgente (paraDireitosTerceiros dupDeclarada : Bool) : Bool :=
  paraDireitosTerceiros || dupDeclarada

/-! ## Base XXX — demarcation -/

/-- Source: DL 168/1994 [anexo] art. Base XXX n.º 1 (vigor 1900-01-01). Plan scale 1:`denominador` admissible. -/
def escalaAdmissivel (denominador : Nat) : Bool := decide (0 < denominador) && decide (denominador ≤ 2000)

/-- Source: DL 168/1994 [anexo] art. Base XXX n.º 2 (vigor 1900-01-01). Deadline for demarcation and plan: one year
from the favourable inspection report for entry into service. -/
def prazoDemarcacao (autoVistoria : Date) : Date := addYears autoVistoria 1

/-! ## Base XXXIII — work plan -/

/-- Source: DL 168/1994 [anexo] art. Base XXXIII n.º 2 (vigor 1900-01-01). A change to the work plan is admissible
only if it does not postpone the entry into service. -/
def alteracaoPlanoAdmissivel (justificada : Bool) (novaEntrada entradaFixada : Date) : Bool :=
  justificada && decide (novaEntrada ≤ entradaFixada)

/-- Source: DL 168/1994 [anexo] art. Base XXXIII n.º 3 (vigor 1900-01-01). Period fixed by GATTEL for the recovery
plan is lawful (never under 10 business days). -/
def prazoRecuperacaoValido (diasUteisFixados : Nat) : Bool := decide (10 ≤ diasUteisFixados)

/-- Source: DL 168/1994 [anexo] art. Base XXXIII n.º 3 (vigor 1900-01-01). GATTEL's decision on the plan on time
(business day of decision after submission). -/
def decisaoGattelNoPrazo (diaUtil : Nat) : Bool := decide (diaUtil ≤ 10)

/-- Source: DL 168/1994 [anexo] art. Base XXXIII n.º 4 (vigor 1900-01-01). GATTEL may impose measures and its own
plan: plan not submitted in time, or judged unable to recover the delay. -/
def gattelPodeImpor (apresentadoNoPrazo permiteRecuperar : Bool) : Bool :=
  !apresentadoNoPrazo || !permiteRecuperar

/-! ## Base XXXIV and XXXVI n.º 1 — approval of designs; start of works -/

/-- Kinds of documents under base XXXIV. -/
inductive Projeto | baseOuEspecial | execucao | pormenor
  deriving DecidableEq, Repr

/-- Source: DL 168/1994 [anexo] art. Base XXXIV n.os 2, 4 e 5 (vigor 1900-01-01). Days to tacit approval. -/
def diasAprovacaoTacita : Projeto → Nat
  | .baseOuEspecial => 60
  | .execucao => 90
  | .pormenor => 15

/-- Source: DL 168/1994 [anexo] art. Base XXXIV n.os 2, 4 e 5 (vigor 1900-01-01). Day (index) of tacit approval,
unless an alteration was requested within the period. -/
def diaAprovacaoTacita (p : Projeto) (apresentacao : Nat) (alteracaoPedidaEm : Option Nat) : Option Nat :=
  match alteracaoPedidaEm with
  | some k => if k ≤ diasAprovacaoTacita p then none else some (apresentacao + diasAprovacaoTacita p)
  | none => some (apresentacao + diasAprovacaoTacita p)

/-- Source: DL 168/1994 [anexo] art. Base XXXVI n.º 1 (vigor 1900-01-01). Works may start on day `d` only after the
execution design is approved (expressly on day `expressa`, or tacitly). -/
def obraPodeIniciar (d apresentacaoExecucao : Nat) (expressa : Option Nat) (alteracao : Option Nat) : Bool :=
  (match expressa with | some e => decide (e < d) | none => false) ||
  (match diaAprovacaoTacita .execucao apresentacaoExecucao alteracao with
   | some t => decide (t < d) | none => false)

theorem prazos_tacitos_ordenados :
    diasAprovacaoTacita .pormenor < diasAprovacaoTacita .baseOuEspecial ∧
    diasAprovacaoTacita .baseOuEspecial < diasAprovacaoTacita .execucao := by decide

/-- Without an express approval, no work starts within 90 days of submitting the execution design. -/
theorem sem_expressa_espera_90 (d a : Nat) (alt : Option Nat) (h : obraPodeIniciar d a none alt = true) :
    a + 90 < d := by
  unfold obraPodeIniciar diaAprovacaoTacita diasAprovacaoTacita at h
  cases alt with
  | none => simp at h; omega
  | some k => by_cases hk : k ≤ 90 <;> simp [hk] at h; omega

/-! ## Base XXXVI n.os 3 e 6 — independent contractors, advertising -/

/-- Source: DL 168/1994 [anexo] art. Base XXXVI n.º 3 (vigor 1900-01-01). Minimum share of the works executed by
independent contractors. -/
def quotaEmpreiteirosIndependentes : Rate := 25000

/-- Source: DL 168/1994 [anexo] art. Base XXXVI n.º 3 (vigor 1900-01-01). Share respected (`quota` milli-percent of
the global value of the works). -/
def quotaIndependentesCumprida (quota : Rate) : Bool := decide (quotaEmpreiteirosIndependentes ≤ quota)

/-- Source: DL 168/1994 [anexo] art. Base XXXVI n.º 6 (vigor 1900-01-01). Advertising allowed (never during the
construction phase). -/
def publicidadePermitida (faseConstrucao : Bool) (outrasRegras : Bool) : Bool := !faseConstrucao && outrasRegras

/-! ## Base XXXVII — liability for restored roads and services -/

/-- Objects of the liability of base XXXVII n.º 4. -/
inductive Restabelecimento | viaOuServico | obraDeArte
  deriving DecidableEq, Repr

/-- Source: DL 168/1994 [anexo] art. Base XXXVII n.º 4 (vigor 1900-01-01). Years of liability for defects. -/
def anosResponsabilidade : Restabelecimento → Nat
  | .viaOuServico => 3
  | .obraDeArte => 5

/-- Source: DL 168/1994 [anexo] art. Base XXXVII n.º 4 (vigor 1900-01-01). The concessionária answers for a defect
appearing on day `d`, counted from the completion of the restoration. -/
def responsavelDeficiencia (r : Restabelecimento) (conclusao d : Date) : Bool :=
  decide (d ≤ addYears conclusao (anosResponsabilidade r))

/-! ## Bases XLIV to XLVI — transfer of the existing crossing -/

/-- Source: DL 168/1994 [anexo] art. Base XLIV n.º 1 (vigor 1900-01-01). Transfer of the existing crossing (0 h). -/
def dataTransferencia : Date := ⟨1996, 1, 1⟩

/-- Source: DL 168/1994 [anexo] art. Base XLIV n.os 1 e 2 (vigor 1900-01-01). Tolls may be charged on day `d` by
the concessionária: on or after the transfer date, after the inspection of base XLVI. -/
def portagemPermitida (vistoriaRealizada : Bool) (d : Date) : Bool :=
  vistoriaRealizada && decide (dataTransferencia ≤ d)

/-- `k` months before `t` (same day, clamped). -/
def mesesAntes (t : Date) (k : Nat) : Date :=
  let n := monthIndex t - k
  ⟨n / 12, n % 12 + 1, min t.d (daysInMonth (n / 12) (n % 12 + 1))⟩

/-- Source: DL 168/1994 [anexo] art. Base XLV n.º 2 (vigor 1900-01-01). Last day for JAE workers to opt. -/
def prazoOpcaoTrabalhadores : Date := mesesAntes dataTransferencia 3

/-- Choice of a JAE worker under base XLV. -/
inductive Opcao | concessionaria | operadora | manterVinculo
  deriving DecidableEq, Repr

/-- Source: DL 168/1994 [anexo] art. Base XLV n.os 1 e 3 (vigor 1900-01-01). The public employment bond ceases
(integration in the concessionária or operator). -/
def cessaVinculoPublico : Opcao → Bool
  | .manterVinculo => false
  | _ => true

/-- Source: DL 168/1994 [anexo] art. Base XLV n.os 1 e 2 (vigor 1900-01-01). The concessionária must admit (or have
the operator admit) a worker who opted in time for transfer and holds a public-service bond. -/
def admissaoObrigatoria (vinculoFuncaoPublica : Bool) (o : Opcao) (dataOpcao : Date) : Bool :=
  vinculoFuncaoPublica && o != .manterVinculo && decide (dataOpcao ≤ prazoOpcaoTrabalhadores)

/-- Source: DL 168/1994 [anexo] art. Base XLVI n.º 1 (vigor 1900-01-01). Last day to request the inspection. -/
def prazoPedidoVistoria : Date := ⟨1995, 10, 1⟩

/-- Source: DL 168/1994 [anexo] art. Base XLVI n.º 2 (vigor 1900-01-01). Last day for the inspection. -/
def prazoVistoria : Date := ⟨1995, 11, 15⟩

/-- Source: DL 168/1994 [anexo] art. Base XLVI n.º 3 (vigor 1900-01-01). JAE must correct a deficiency noted in the
report by at least two of GATTEL, JAE and the concessionária. -/
def jaeDeveCorrigir (gattel jae concessionaria : Bool) : Bool :=
  (if gattel then 1 else 0) + (if jae then 1 else 0) + (if concessionaria then 1 else 0) ≥ (2 : Nat)

theorem prazo_opcao_eq : prazoOpcaoTrabalhadores = ⟨1995, 10, 1⟩ := by decide

/-- The workers' option deadline is the same day as the deadline to request the inspection, and both precede the
latest inspection date and the transfer. -/
theorem calendario_transferencia :
    prazoOpcaoTrabalhadores = prazoPedidoVistoria ∧ prazoPedidoVistoria < prazoVistoria ∧
    prazoVistoria < dataTransferencia := by decide

/-- GATTEL and the concessionária together bind JAE to correct, even against JAE's view. -/
theorem jae_vencida : jaeDeveCorrigir true false true = true ∧ jaeDeveCorrigir true false false = false := by
  decide

end Law.Acts.DL_168_1994.P013
