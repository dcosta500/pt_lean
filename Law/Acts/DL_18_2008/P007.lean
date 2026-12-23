import Law.Prazos.Counting

/-!
# Código dos Contratos Públicos (DL 18/2008, anexo) — arts. 464-G, 471 and 472

## Formalized
* art. 464-G — effect of a conciliation request on prescription and caducidade periods
  (`retoma`, `fimPrazoAcao`).
* art. 471 — counting of periods during the execution of administrative contracts (`aplica471`,
  `termo`, `fechado`, `fim`, `prazo471`).
* art. 472 — reports to the European Commission every three years (n.º 1: `relatorioPara`,
  `anoDeRelatorio`, `relatoriosCumpridos`), yearly compilation of court decisions by 30 September (n.º 3:
  `naCompilacao`, `compilacaoCumprida`), and publication on the portal (n.º 4: `comunicacaoPortal`).

## Modelling choices and readings
* Days are `Date.toDays` numbers; the holiday calendar `Law.Prazos.Cal` is a parameter. A period ending on
  day `e` ends at 24h of `e`.
* 464-G says the request "interrompe" the periods, which then "voltam a correr". Under the Código Civil
  (art. 326 n.º 1, on prescription) interruption wipes out the time already elapsed and a new full period runs
  (`Leitura.prazoNovo`); "voltam a correr" can also be read as the old period resuming with what was left
  (`Leitura.prazoRestante`). The article does not choose, and for caducidade the Código Civil has no rule on the
  effects of interruption. `leituras_diferem` gives the exact difference. The period is given in days.
* 464-G speaks only of failure (impossible or unviable conciliation). While the request is pending the
  text gives no restart date, and none either when an agreement is reached: both give `none`.
  So does a notification from before the request, which cannot be about that request.
* 471 n.º 1 d) sends the end to the "1.º dia útil seguinte". `fim` applies the rule until it reaches a day that
  does not itself trigger it; `fimUmPasso` applies it once. `um_passo_igual` says when they agree, and
  `um_passo_ferias` shows that the one-step reading would leave an act in court still inside the judicial
  holidays, which makes `fim` the sensible reading of n.º 2.
* 471 does not repeat CC 279 d) ("oito ou quinze dias" = one or two weeks). `termo` counts the days as written;
  whether CC 279 d) still applies through CCP art. 280 n.º 4 is left open (`quinze_dias`).
* 472 n.º 1 does not say in which year the three-year cycle starts: it is a parameter.

## Findings
* Art. 472 n.º 3 (`remissao_472_desatualizada`, outdated reference): it identifies the decisions
  to be compiled by «n.º 4 do artigo 285.º» and «n.º 7 do artigo 287.º», and the latter is revoked
  («[Revogado.]»; Lei 30/2021 art. 26: «os n.os 5 a 8 do artigo 287.º»). The reference stayed in
  the wording in force since 2026-10-01, given by DL 177/2026, which also amended arts. 283-A and
  287; that act and any rectification of it are not in the DB. Only the reference to a revoked
  paragraph is claimed. Art. 283-A n.º 3 lets the court keep the contract if it shortens it or
  imposes a pecuniary sanction; it is not claimed that those decisions stay out of the compilation
  and of the portal, since the reference can be read as made to that rule. The old wording of
  art. 287 n.º 7 is not in the DB, so the two texts were not compared.

## Left out
* 472 n.º 2 (where IMPIC collects its data), the role of the Conselho Superior dos Tribunais Administrativos e
  Fiscais as source of the information (n.º 3) and the portaria foreseen in n.º 4: organisational.
* Repeated conciliation requests on the same dispute (464-G does not address them).
-/

namespace Law.Acts.DL_18_2008.P007
open Law Law.Date Law.Prazos

/-! ## Art. 464-G — conciliation request and limitation periods -/

/-- State of the conciliation attempt. The two failure cases carry the day on which the *requesting* party was
notified of the failure. -/
inductive Conciliacao where
  | pendente
  | acordo
  /-- Notified that the attempt could not be held. -/
  | impossivel (notificacao : Nat)
  /-- Notified that conciliation is not viable. -/
  | inviavel (notificacao : Nat)
  deriving DecidableEq, Repr

/-- The two readings of "interrompe … voltam a correr" (see the header). -/
inductive Leitura where
  | prazoNovo
  | prazoRestante
  deriving DecidableEq, Repr

/-- Source: DL 18/2008 [anexo] art. 464-G (vigor 1900-01-01). Day on which the interrupted periods run again:
30 days after the requesting party is notified that the attempt is impossible or unviable; no such day exists while
the request is pending or if there is an agreement. A notification from before the request (`req`)
does not count. -/
def retoma (req : Nat) : Conciliacao → Option Nat
  | .pendente | .acordo => none
  | .impossivel d | .inviavel d => if req ≤ d then some (d + 30) else none

/-- Source: DL 18/2008 [anexo] art. 464-G (vigor 1900-01-01). Last day of a prescription or caducidade period of
`prazo` days that began on day `inicio` (not counted), when conciliation is requested on day `req ≥ inicio`. A
request made after the period ended has nothing to interrupt. Otherwise the period stops and runs again from
`retoma`: in full or for the days left, according to the reading. `none`: the period is not running. -/
def fimPrazoAcao (l : Leitura) (inicio prazo req : Nat) (c : Conciliacao) : Option Nat :=
  if inicio + prazo < req then some (inicio + prazo)
  else (retoma req c).map fun r => match l with
    | .prazoNovo => r + prazo
    | .prazoRestante => r + (prazo - (req - inicio))

/-- The two readings differ by exactly the time already elapsed when conciliation was requested. -/
theorem leituras_diferem (inicio prazo req d : Nat) (h0 : inicio ≤ req)
    (h1 : req ≤ inicio + prazo) (h2 : req ≤ d) :
    ∃ novo resto, fimPrazoAcao .prazoNovo inicio prazo req (.inviavel d) = some novo ∧
      fimPrazoAcao .prazoRestante inicio prazo req (.inviavel d) = some resto ∧
      novo = resto + (req - inicio) := by
  have h : ¬ inicio + prazo < req := by omega
  refine ⟨d + 30 + prazo, d + 30 + (prazo - (req - inicio)), ?_, ?_, ?_⟩
  · simp [fimPrazoAcao, retoma, h, h2]
  · simp [fimPrazoAcao, retoma, h, h2]
  · omega

/-- Under the reading least favourable to the claimant, a timely request postpones the end of the period by the
time until the notification plus 30 days. So even a request refused on the same day gains 30 days. -/
theorem ganho_minimo (inicio prazo req d : Nat) (h0 : inicio ≤ req) (h1 : req ≤ inicio + prazo)
    (h2 : req ≤ d) :
    fimPrazoAcao .prazoRestante inicio prazo req (.inviavel d) =
      some (inicio + prazo + (d - req) + 30) := by
  have h : ¬ inicio + prazo < req := by omega
  simp only [fimPrazoAcao, retoma, h, h2, if_false, if_true, Option.map_some, Option.some.injEq]
  omega

/-- A notification from before the request does not make the period run: with 100 days from day 0, a
request on day 50 and a notification on day 10, the end is not brought forward to day 90. -/
theorem notificacao_anterior_nao_conta (l : Leitura) :
    fimPrazoAcao l 0 100 50 (.inviavel 10) = none := by
  cases l <;> decide

/-! ## Art. 471 — counting periods during contract execution -/

/-- Source: DL 18/2008 [anexo] art. 471 n.º 1 (vigor 1900-01-01). Scope: periods in the execution phase of public
contracts that have the nature of an administrative contract. -/
def aplica471 (contratoPublico naturezaAdministrativa faseExecucao : Bool) : Bool :=
  contratoPublico && naturezaAdministrativa && faseExecucao

/-- A period as fixed by law or contract. -/
inductive Periodo where
  | dias (n : Nat)
  | semanas (n : Nat)
  | meses (n : Nat)
  | anos (n : Nat)
  deriving DecidableEq, Repr

/-- Source: DL 18/2008 [anexo] art. 471 n.º 1 a), b), c) (vigor 1900-01-01). Day on which a period ends before any
transfer, counted from the date `t` of the event: the day of the event is not counted (a); days are continuous,
weekends and holidays included (b); weeks, months and years end on the corresponding day, or on the last day of the
month if it has no such day (c, through `Law.Prazos.addMonths`). -/
def termo (t : Date) : Periodo → Nat
  | .dias n => t.toDays + n
  | .semanas n => t.toDays + 7 * n
  | .meses n => (addMonths t n).toDays
  | .anos n => (addMonths t (12 * n)).toDays

/-- The act to be done within the period. -/
structure Acto where
  /-- Days on which the service before which the act must be done is not open to the public, or does not work during
  its normal hours (constantly `false` if the act is not done before a service). -/
  servicoFechado : Nat → Bool
  /-- The act must be done in court. -/
  emJuizo : Bool

/-- Source: DL 18/2008 [anexo] art. 471 n.ºs 1 d) e 2 (vigor 1900-01-01). Days on which a period cannot end:
Saturday, Sunday, holiday, a day the service is closed or not working normal hours, and, for acts in court only,
judicial holidays. -/
def fechado (C : Cal) (a : Acto) (d : Nat) : Bool :=
  isSat d || isSun d || C.hol d || a.servicoFechado d || (a.emJuizo && C.fer d)

/-- Source: DL 18/2008 [anexo] art. 471 n.ºs 1 d) e 2 (vigor 1900-01-01). Day on which the period ends after the
transfer: the first day from `termo` on that is not `fechado` (search limited to 1000 days, see `fim_spec`). -/
def fim (C : Cal) (a : Acto) (t : Date) (p : Periodo) : Nat :=
  firstFrom (fun d => !fechado C a d) 1000 (termo t p)

/-- Source: DL 18/2008 [anexo] art. 471 n.ºs 1 e 2 (vigor 1900-01-01). End of a period under the article; `none` when
the period is outside its scope. -/
def prazo471 (contratoPublico naturezaAdministrativa faseExecucao : Bool)
    (C : Cal) (a : Acto) (t : Date) (p : Periodo) : Option Nat :=
  if aplica471 contratoPublico naturezaAdministrativa faseExecucao then some (fim C a t p) else none

/-- Other reading of 471 n.º 1 d): a single transfer to the next *dia útil* (Monday to Friday, not a holiday), even if
the service is closed, or the courts are in holidays, on that day. -/
def fimUmPasso (C : Cal) (a : Acto) (t : Date) (p : Periodo) : Nat :=
  if fechado C a (termo t p) then firstFrom C.biz 999 (termo t p + 1) else termo t p

/-- `fim` is the first admissible day, whenever there is one in the 1000 days searched. -/
theorem fim_spec (C : Cal) (a : Acto) (t : Date) (p : Periodo)
    (h : ∃ d, termo t p ≤ d ∧ d < termo t p + 1000 ∧ fechado C a d = false) :
    termo t p ≤ fim C a t p ∧ fechado C a (fim C a t p) = false ∧
      ∀ z, termo t p ≤ z → z < fim C a t p → fechado C a z = true := by
  obtain ⟨d, h1, h2, h3⟩ := h
  have hle : fim C a t p ≤ d := firstFrom_le_of _ _ _ d h1 (by simp [h3])
  refine ⟨firstFrom_ge _ _ _, ?_, ?_⟩
  · rcases firstFrom_hit (fun d => !fechado C a d) 1000 (termo t p) with h | h
    · simpa [fim] using h
    · unfold fim at hle; omega
  · intro z hz1 hz2
    simpa using firstFrom_skip (fun d => !fechado C a d) 1000 (termo t p) z hz1 hz2

/-- A period whose term falls later never ends earlier after the transfer. -/
theorem fim_mono (C : Cal) (a : Acto) (t : Date) (p q : Periodo) (h : termo t p ≤ termo t q) :
    fim C a t p ≤ fim C a t q := firstFrom_mono _ _ _ _ h

/-- A day that is not `fechado` is a *dia útil*. -/
theorem aberto_util (C : Cal) (a : Acto) (d : Nat) (h : fechado C a d = false) : C.biz d = true := by
  simp only [fechado, isSat, isSun, Bool.or_eq_false_iff, beq_eq_false_iff_ne] at h
  have : wd d < 7 := Nat.mod_lt _ (by omega)
  simp only [Cal.biz, Bool.and_eq_true, decide_eq_true_eq, Bool.not_eq_true']
  exact ⟨by omega, h.1.1.2⟩

/-- The two readings of d) agree whenever the next *dia útil* is itself an admissible day. They can only
differ when the service is closed, or the courts are in holidays, on that day. -/
theorem um_passo_igual (C : Cal) (a : Acto) (t : Date) (p : Periodo)
    (h : fechado C a (fimUmPasso C a t p) = false) : fimUmPasso C a t p = fim C a t p := by
  have hge : termo t p ≤ fimUmPasso C a t p := by
    unfold fimUmPasso; split
    · exact Nat.le_trans (Nat.le_succ _) (firstFrom_ge _ _ _)
    · exact Nat.le_refl _
  have hle : fim C a t p ≤ fimUmPasso C a t p := firstFrom_le_of _ _ _ _ hge (by simp [h])
  refine Nat.le_antisymm ?_ hle
  have hf : fechado C a (fim C a t p) = false := by
    rcases firstFrom_hit (fun d => !fechado C a d) 1000 (termo t p) with h' | h'
    · simpa [fim] using h'
    · have h1 : fimUmPasso C a t p ≤ termo t p + 1000 := by
        unfold fimUmPasso; split
        · have := firstFrom_le C.biz 999 (termo t p + 1); omega
        · omega
      have h2 : fim C a t p = termo t p + 1000 := h'
      have he : fim C a t p = fimUmPasso C a t p := by omega
      rw [he]; exact h
  unfold fimUmPasso
  split
  · rename_i hc
    have hne : fim C a t p ≠ termo t p := by intro e; rw [e] at hf; simp [hf] at hc
    have hg : termo t p ≤ fim C a t p := firstFrom_ge _ _ _
    exact firstFrom_le_of _ _ _ _ (by omega) (aberto_util C a _ hf)
  · exact firstFrom_ge _ _ _

/-- An act to be done in court, with no closure of the service besides the calendar. -/
def actoEmJuizo : Acto := ⟨fun _ => false, true⟩

/-- Why d) must be applied until an admissible day is reached. A 10-day period for an act in court, from an event on
10 July 2026, ends on Monday 20 July, in the judicial holidays. One step only moves it to 21 July, still inside
them, so n.º 2 would achieve nothing; `fim` gives 1 September. -/
theorem um_passo_ferias :
    fimUmPasso pt actoEmJuizo ⟨2026, 7, 10⟩ (.dias 10) = toDays ⟨2026, 7, 21⟩ ∧
    pt.fer (toDays ⟨2026, 7, 21⟩) = true ∧
    fim pt actoEmJuizo ⟨2026, 7, 10⟩ (.dias 10) = toDays ⟨2026, 9, 1⟩ := by
  decide +kernel

/-- For a period in days, art. 471 never ends before the general rule of CC 279 (`Law.Prazos.ccEnd`), which
transfers only from Sundays and holidays, for every calendar and every service. -/
theorem nunca_antes_do_CC (C : Cal) (a : Acto) (t : Date) (n : Nat)
    (h : fechado C a (fim C a t (.dias n)) = false) :
    ccEnd C t.toDays n ≤ fim C a t (.dias n) := by
  have h1 : t.toDays + n ≤ fim C a t (.dias n) := firstFrom_ge _ _ _
  have h2 : ccEff n ≤ n := by unfold ccEff; split <;> (try split) <;> omega
  refine firstFrom_le_of _ _ _ _ (by omega) ?_
  simp only [fechado, Bool.or_eq_false_iff] at h
  simp [ccOpen, h.1.1.1.2, h.1.1.2]

/-- "15 dias" from Monday 1 March 2027: 16 March by art. 471 as written, 15 March if CC 279 d) ("quinze dias" = two
weeks) also applies. -/
theorem quinze_dias :
    fim pt ⟨fun _ => false, false⟩ ⟨2027, 3, 1⟩ (.dias 15) = toDays ⟨2027, 3, 16⟩ ∧
    ccEnd pt (toDays ⟨2027, 3, 1⟩) 15 = toDays ⟨2027, 3, 15⟩ := by
  decide +kernel

/-- The same number of days never ends earlier in the formation phase (art. 470 n.º 1: CPA art. 87, business days,
`Law.Prazos.cpaEnd`) than in the execution phase (art. 471), for the same service outside the courts. The
continuous periods of art. 470 n.º 3 are not covered by this comparison. -/
theorem execucao_nunca_depois_da_formacao (C : Cal) (t : Date) (n : Nat)
    (h : C.opn (cpaEnd C false t.toDays n) = true) :
    fim C ⟨C.tol, false⟩ t (.dias n) ≤ cpaEnd C false t.toDays n := by
  have h1 : t.toDays + n ≤ cpaEnd C false t.toDays n :=
    Nat.le_trans (addC_ge C.biz t.toDays n) (roll_ge C.opn _)
  refine firstFrom_le_of _ _ _ _ h1 ?_
  generalize cpaEnd C false t.toDays n = d at h
  simp only [Cal.opn, Cal.biz, Bool.and_eq_true, decide_eq_true_eq, Bool.not_eq_true'] at h
  obtain ⟨⟨hw, hh⟩, ht⟩ := h
  have h5 : wd d ≠ 5 := by omega
  have h6 : wd d ≠ 6 := by omega
  simp [fechado, isSat, isSun, hh, ht, h5, h6]

/-! ## Art. 472 — obligations towards the European Commission -/

/-- Contract types named in 472 n.º 1, and any other. -/
inductive TipoContrato where
  | locacaoOuAquisicaoBens
  | aquisicaoServicos
  | empreitadaObrasPublicas
  | concessaoObrasPublicas
  | concessaoServicos
  | outro
  deriving DecidableEq, Repr

/-- The three reports of 472 n.º 1. -/
inductive Relatorio where
  | bensEServicos
  | estatisticoEmpreitadas
  | estatisticoConcessoes
  deriving DecidableEq, Repr

/-- Source: DL 18/2008 [anexo] art. 472 n.º 1 (vigor 2026-10-01). Report that covers each contract type; `none` for
types the paragraph does not name. -/
def relatorioPara : TipoContrato → Option Relatorio
  | .locacaoOuAquisicaoBens | .aquisicaoServicos => some .bensEServicos
  | .empreitadaObrasPublicas => some .estatisticoEmpreitadas
  | .concessaoObrasPublicas | .concessaoServicos => some .estatisticoConcessoes
  | .outro => none

/-- Source: DL 18/2008 [anexo] art. 472 n.º 1 (vigor 2026-10-01). Years in which the reports are due: every three
years, from a first year the text does not give. -/
def anoDeRelatorio (primeiro ano : Nat) : Bool := decide (primeiro ≤ ano) && (ano - primeiro) % 3 == 0

/-- Monitoring information that the reports include "se for o caso" (472 n.º 1). -/
inductive Informacao where
  | duvidasOuAplicacaoIncorreta
  | participacaoPME
  /-- Prevention, detection and notification of fraud, corruption, conflicts of interest and other serious
  irregularities. -/
  | fraudeCorrupcaoConflitos
  deriving DecidableEq, Repr

/-- A report as sent by IMPIC, I. P., to the Commission. -/
structure Envio where
  relatorio : Relatorio
  ano : Nat
  /-- Judgment: "dados de monitorização adequados". -/
  dadosAdequados : Bool
  contem : Informacao → Bool

/-- Source: DL 18/2008 [anexo] art. 472 n.º 1 (vigor 2026-10-01). IMPIC, I. P., has complied for `ano`: if it is a
reporting year, each of the three reports was sent, with adequate monitoring data and every item of information that
was applicable (`seForOCaso`, a judgment). -/
def relatoriosCumpridos (primeiro ano : Nat) (seForOCaso : Relatorio → Informacao → Bool) (envios : List Envio) :
    Prop :=
  anoDeRelatorio primeiro ano = true →
    ∀ r : Relatorio, ∃ e ∈ envios, e.relatorio = r ∧ e.ano = ano ∧ e.dadosAdequados = true ∧
      ∀ i, seForOCaso r i = true → e.contem i = true

/-- Provision under which a court or arbitral tribunal set aside the consequence (annulment, or ineffectiveness in the
former art. 287) that the defect would have had for the contract. -/
inductive Fundamento where
  | art283n4
  | art283An3
  | art285n4
  /-- Revoked by Lei 30/2021 art. 26; kept because 472 n.º 3 still cites it. -/
  | art287n7
  deriving DecidableEq, Repr

structure Decisao where
  fundamento : Fundamento
  /-- Day on which the decision became final (*trânsito em julgado*). -/
  transito : Date
  deriving DecidableEq, Repr

/-- Source: DL 18/2008 [anexo] art. 472 n.º 3 (vigor 2026-10-01). The provisions the paragraph refers to: "n.º 4 do
artigo 285.º" and "n.º 7 do artigo 287.º". -/
def citadoNo472 : Fundamento → Bool
  | .art285n4 | .art287n7 => true
  | .art283n4 | .art283An3 => false

/-- Whether the provision is in the text in force: 287 n.º 7 reads "[Revogado.]"; the others are in force. -/
def emVigor : Fundamento → Bool
  | .art287n7 => false
  | _ => true

/-- Source: DL 18/2008 [anexo] art. 472 n.º 3 (vigor 2026-10-01). The decision belongs in the compilation sent in
`ano`: it became final in the previous year and was given under one of the provisions cited. -/
def naCompilacao (ano : Nat) (d : Decisao) : Bool := d.transito.y + 1 == ano && citadoNo472 d.fundamento

/-- Source: DL 18/2008 [anexo] art. 472 n.º 3 (vigor 2026-10-01). IMPIC, I. P., has complied for `ano`: the
compilation was sent to the Commission in that year, by 30 September, with every decision that belongs in it
(`decisoes`: the decisions given, as reported by the Conselho Superior dos Tribunais Administrativos e Fiscais). -/
def compilacaoCumprida (ano : Nat) (decisoes : List Decisao) (envio : Date) (compilacao : List Decisao) : Prop :=
  envio.y = ano ∧ envio ≤ ⟨ano, 9, 30⟩ ∧ ∀ d ∈ decisoes, naCompilacao ano d = true → d ∈ compilacao

/-- What was communicated to the public contracts portal about a decision. -/
structure Comunicacao where
  decisao : Decisao
  comFundamentacao : Bool
  viaEletronica : Bool

/-- Source: DL 18/2008 [anexo] art. 472 n.º 4 (vigor 2026-10-01). Every decision referred to in n.º 3 must be
communicated to the portal, with its reasoning and electronically. The paragraph sets no deadline and does not say
who must do it; the terms are left to a portaria. -/
def comunicacaoPortal (d : Decisao) (cs : List Comunicacao) : Prop :=
  citadoNo472 d.fundamento = true →
    ∃ c ∈ cs, c.decisao = d ∧ c.comFundamentacao = true ∧ c.viaEletronica = true

/-- **Finding.** Of the two provisions that art. 472 n.º 3 cites, only art. 285 n.º 4 is in force:
art. 287 n.º 7 is revoked. The last two members only hold with the reference taken to the letter,
which leaves out art. 283-A n.º 3; read as made to that rule, its decisions are compiled and
communicated. -/
theorem remissao_472_desatualizada :
    (∀ f, (citadoNo472 f && emVigor f) = true ↔ f = .art285n4) ∧
    (∀ ano t, naCompilacao ano ⟨.art283An3, t⟩ = false) ∧
    (∀ t, comunicacaoPortal ⟨.art283An3, t⟩ []) := by
  refine ⟨fun f => by cases f <;> decide, fun ano t => by simp [naCompilacao, citadoNo472], fun t h => ?_⟩
  simp [citadoNo472] at h

end Law.Acts.DL_18_2008.P007
