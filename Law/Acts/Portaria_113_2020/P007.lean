import Law.Common

/-!
# Portaria 113/2020 (Regulamento do regime de apoio à cessação temporária das atividades de pesca de arrasto
costeiro, COVID-19), part 7

## Articles formalized
Anexo: 4 (owners of 2020 bottom-trawl licences in mesh classes 55-59, 65-69, ≥ 70 mm; their fishers),
5 (vessel ≥ 120 days of activity in the two prior civil years; licence transfer adds the predecessor's activity),
6 (owner's regularised tax/social-security status up to the first payment request; fisher conditions a)-c) and the
pro-rata minimum of n.º 3), 7 (stops of 18 March – 31 December 2020: 60-day cap, 5-day counting rule, 14-day
minimum, 5-day gap, notification deadlines, health-authority exemptions of n.º 7), 7-A (stops from 14 October 2020:
30-day cap within the window, 60-day overall cap excluding COVID-19 illness, notification deadlines), 8 (financial
compensation per the annex formula; 21,5 €/day per crew member), 10 (15 / 20 working-day deadlines, refusal for
missing documents, what the DRAP checks), 11 (30 working-day acceptance deadline and lapse), 12 (75 % + 25 %
tranches, accepted proofs of payment to the crew, 10 working-day proof deadline with extension).
Triaged: none.

## Modelling choices and readings
* Money in cents (`Cents`), rates in milli-percent. The annex formula (defined locally, own Source line) is
  `P = R × C / (365 − defeso) × 0,80` per day with `C = 0,26`; the total for `D` stop days is floored once to the
  cent (the text does not say how to round). The asterisk "descontar-se o correspondente ao período de defeso" is
  read as subtracting the closed-season days from 365.
* Stops are closed day intervals (`Stop`, first and last day). The entry into force of the regulamento is the day
  after publication (decreto art. 2; publication 2020-05-09), defined locally as `entradaEmVigor`.
* Art. 7 n.º 2: a stop before entry into force shorter than 5 consecutive days is simply not counted (not supported);
  n.º 3: a facultative (non-health) stop after entry into force shorter than 14 days makes the plan non-compliant.
  The 5-day gap applies between consecutive facultative post-entry stops, taken in list order (list assumed sorted).
  Health-authority stops (n.º 7) are exempt from the 60-day cap and the 14-day minimum but still lie in the window.
* Art. 7 n.º 4 c) (health stops) is read as lex specialis over a) and b). The "presente alteração" date of
  n.º 4 c) is a parameter. Art. 7-A n.º 1 a): the end of the calamity/emergency is an optional parameter.
* Working-day deadlines use an input calendar `isWorkingDay`. "No prazo de n dias úteis contados de X": the act is in
  time if fewer than n working days have elapsed after X, or exactly n and the act day is itself a working day.
  "Com n dias úteis de antecedência": at least n working days strictly between the notice and the first stop day.
* Art. 6 n.º 3: the reduced minimum is `120 × elapsed / (length of the two prior civil years)`, compared by
  cross-multiplication (no rounding). "Há menos de dois anos" is tested against the same calendar date two years
  before the application.
* Judgement calls (DGRM confirmation, budget cover, "motivo justificado", "motivo não imputável", other EU and
  national conditions) are `Bool` inputs.

## Notes (not findings)
* Art. 8 n.º 1 a) says the compensation "tem por base 80 % do rendimento"; the annex applies 0,80 to `R × 0,26`,
  i.e. 20,8 % of annual income pro-rated per day. 8 n.º 1 a) itself defers to the annex, so this is a note
  (`compFinanceira_ano_inteiro`: a full-year stop gives 20,8 % of `R`).
* Art. 4 n.º 1 leaves out mesh sizes below 55 mm and 60-64 mm (`malhagem_60_64_excluida`): a policy choice.
* Art. 7 n.º 4 has two e-mail addresses ("covid-cessacao@" in art. 7, "covidcessacao@" in art. 7-A): DB/drafting slip.
* Art. 7-A n.º 3 (≥ 5 days after 10 December) adds little to n.º 2, under which a stop shorter than 5 days is
  not counted anyway; it only turns such a stop into non-compliance.
* Art. 7-A n.º 4 a)/b) ("iniciada antes de 2 de novembro" / "a realizar após 1 de novembro") partition all stops
  (`notif7A_particao`).
* Art. 8 n.º 2 and 12 n.º 1: the salary compensation is paid to the owner, who must pass it on (12 n.º 1 b), n.º 4).
* With the 60-day cap and the 14-day minimum, at most 4 facultative post-entry stops fit under art. 7
  (`art7_no_maximo_quatro_paragens`); the crew compensation under the art. 7 cap is at most 1 290 € per crew member
  (`compSalarial_art7_max`). A vessel that already used 60 supported non-COVID days gets no day under 7-A
  (`art7A_esgotado`).

## Findings
* `pescador_novo_no_ano_excluido`: depends on the reading. For a fisher who started «há menos de
  dois anos», art. 6 n.º 3 reduces the minimum activity of n.º 2 a), «com referência ao período de
  dois anos», «proporcionalmente ao tempo decorrido entre o ingresso na atividade e a data do pedido
  de apoio». N.º 2 a) counts the days worked «nos dois anos civis anteriores à data da apresentação
  do pedido de apoio».
  - the days of a) are still only those of the two prior civil years: a fisher who started in the
    year of the application has none, the reduced minimum is still positive, and he can never
    qualify; n.º 3 only helps those who started in the two prior civil years;
  - under n.º 3 the days count up to the application (`pescadorEligivelAlt`): that fisher can reach
    the reduced minimum. No defect.

## Left out
Art. 7 n.º 5 and 7-A n.º 5 (forwarding of the notice); 7-A n.º 7 (budget cover); 8 n.º 2 (payment
to the owner; see the notes); 10 n.ºs 4, 5 and 8 and 11 n.º 1 (internal procedure, form of
acceptance); art. 9 (applications), 13-17 and the content of the DL 159/2014 provisions cited by
arts. 10-11 (not read); the CPA hearing of art. 10 n.º 6; electronic submission formalities of
art. 12 n.º 2-3.
-/

namespace Law.Acts.Portaria_113_2020.P007
open Law

/-! ## Calendar helpers -/

/-- Number of working days among day indices `[lo, hi)`. -/
def wdIn (isWorkingDay : Date → Bool) (lo hi : Nat) : Nat :=
  ((List.range (hi - lo)).filter (fun k => isWorkingDay (Date.ofDays (lo + k)))).length

/-- Working days `t` with `a < t ≤ b`. -/
def wdAfter (isWorkingDay : Date → Bool) (a b : Date) : Nat :=
  wdIn isWorkingDay (a.toDays + 1) (b.toDays + 1)

/-- "No prazo de `n` dias úteis contados de `start`": the act on `act` is in time. -/
def withinWD (isWorkingDay : Date → Bool) (n : Nat) (start act : Date) : Bool :=
  decide (wdAfter isWorkingDay start act < n) ||
    (decide (wdAfter isWorkingDay start act = n) && isWorkingDay act)

/-- "Com `n` dias úteis de antecedência": at least `n` working days strictly between notice and start. -/
def advanceWD (isWorkingDay : Date → Bool) (n : Nat) (notice start : Date) : Bool :=
  decide (n ≤ wdIn isWorkingDay (notice.toDays + 1) start.toDays)

/-- Source: Portaria 113/2020 [decreto] art. 2 (vigor 1900-01-01). Entry into force "no dia seguinte ao da sua
publicação" (publication 2020-05-09), hence 2020-05-10; used for "entrada em vigor do presente regulamento". -/
def entradaEmVigor : Date := ⟨2020, 5, 10⟩

/-! ## Art. 4 — beneficiaries -/

/-- Source: Portaria 113/2020 [anexo] art. 4 n.º 1 (vigor 2020-11-02). Mesh classes 55-59 mm, 65-69 mm, ≥ 70 mm. -/
def malhagemAbrangida (mm : Nat) : Bool :=
  (55 ≤ mm && mm ≤ 59) || (65 ≤ mm && mm ≤ 69) || 70 ≤ mm

/-- Source: Portaria 113/2020 [anexo] art. 4 n.º 1 (vigor 2020-11-02). The owner is a beneficiary if the vessel is
licensed in 2020 for bottom trawl with a covered mesh class. -/
def armadorBeneficiario (licenciada2020 arrastoFundo : Bool) (malhagem : Nat) : Bool :=
  licenciada2020 && arrastoFundo && malhagemAbrangida malhagem

/-- Source: Portaria 113/2020 [anexo] art. 4 n.º 2 (vigor 2020-11-02). Fishers working aboard such vessels. -/
def pescadorTemAcesso (licenciada2020 arrastoFundo : Bool) (malhagem : Nat) (trabalhaABordo : Bool) : Bool :=
  armadorBeneficiario licenciada2020 arrastoFundo malhagem && trabalhaABordo

theorem malhagem_60_64_excluida : ∀ mm, 60 ≤ mm → mm ≤ 64 → malhagemAbrangida mm = false := by
  intro mm h1 h2
  simp [malhagemAbrangida]
  omega

/-! ## Art. 5 — eligibility of the operation -/

/-- Source: Portaria 113/2020 [anexo] art. 5 n.º 1 (vigor 1900-01-01). The vessel operated ≥ 120 days in the two
civil years before the application; n.º 2: if it was licensed later by licence transfer, the activity of the
vessels involved (`diasTransferente`) is also taken into account. -/
def operacaoElegivel (diasEmbarcacao : Nat) (porTransferencia : Bool) (diasTransferente : Nat) : Bool :=
  decide (120 ≤ diasEmbarcacao + (if porTransferencia then diasTransferente else 0))

/-! ## Art. 6 — eligibility of owners and fishers -/

/-- Source: Portaria 113/2020 [anexo] art. 6 n.º 1 (vigor 2020-08-26). The owner meets the EU/national conditions
and has a regularised tax and social-security status, which may be checked up to the first payment request. -/
def armadorElegivel (outrasCondicoes : Bool) (regularizadaEm : Option Date) (primeiroPedidoPagamento : Date) :
    Bool :=
  outrasCondicoes &&
    match regularizadaEm with
    | some d => decide (d ≤ primeiroPedidoPagamento)
    | none => false

/-- Length in days of the two civil years before the year of `app`. -/
def doisAnosCivis (app : Date) : Nat :=
  (Date.toDays ⟨app.y, 1, 1⟩) - (Date.toDays ⟨app.y - 2, 1, 1⟩)

/-- Source: Portaria 113/2020 [anexo] art. 6 n.º 3 (vigor 2020-08-26). Started aboard "há menos de dois anos". -/
def iniciouHaMenosDeDoisAnos (inicio app : Date) : Bool :=
  decide ((⟨app.y - 2, app.m, app.d⟩ : Date) < inicio)

/-- Source: Portaria 113/2020 [anexo] art. 6 n.º 2 a) (vigor 2020-08-26). ≥ 120 days aboard a covered vessel in the
two prior civil years; n.º 3: for a fisher who started less than two years before, the minimum is reduced in
proportion to the time elapsed between the start and the application (cross-multiplied, exact). -/
def atividadeMinimaOk (diasNosDoisAnos : Nat) (inicio app : Date) : Bool :=
  if iniciouHaMenosDeDoisAnos inicio app then
    decide (120 * (app.toDays - inicio.toDays) ≤ diasNosDoisAnos * doisAnosCivis app)
  else decide (120 ≤ diasNosDoisAnos)

/-- Source: Portaria 113/2020 [anexo] art. 6 n.º 2 (vigor 2020-08-26). Fisher eligible for the salary compensation:
a) minimum activity (with n.º 3); b) works on the immobilised vessel at the start of the stop, or was then on sick
leave / statutory holidays with work aboard proven just before; c) registered with Social Security (d) revoked). -/
def pescadorElegivel (diasNosDoisAnos : Nat) (inicio app : Date)
    (trabalhaNoInicio baixaOuFerias trabalhoAnteriorComprovado inscritoSS : Bool) : Bool :=
  atividadeMinimaOk diasNosDoisAnos inicio app &&
    (trabalhaNoInicio || (baixaOuFerias && trabalhoAnteriorComprovado)) && inscritoSS

/-- Alternative reading of 6 n.º 3: days counted from the start of activity up to the application (`diasAtePedido`). -/
def pescadorEligivelAlt (diasAtePedido : Nat) (inicio app : Date) : Bool :=
  atividadeMinimaOk diasAtePedido inicio app

/-- Finding that depends on the reading: if the days of 6 n.º 2 a) are only those of the two prior
civil years, a fisher who started in the year of the application, before it, has none and can never
qualify, even with the n.º 3 reduction. No defect if the days count up to the application
(`pescadorEligivelAlt`). -/
theorem pescador_novo_no_ano_excluido (inicio app : Date) (b c d e : Bool)
    (hy : inicio.y = app.y) (hy2 : 2 ≤ app.y) (hm : app.m ≤ 12) (hd : app.d ≤ 31)
    (hlt : inicio.toDays < app.toDays) :
    pescadorElegivel 0 inicio app b c d e = false := by
  have hless : iniciouHaMenosDeDoisAnos inicio app = true := by
    simp only [iniciouHaMenosDeDoisAnos, decide_eq_true_eq]
    show Date.key ⟨app.y - 2, app.m, app.d⟩ < inicio.key
    simp only [Date.key]
    rw [hy]; omega
  simp only [pescadorElegivel, atividadeMinimaOk, hless, if_true, Nat.zero_mul]
  have : ¬ (120 * (app.toDays - inicio.toDays) ≤ 0) := by omega
  simp [this]

/-! ## Art. 7 — stops between 18 March and 31 December 2020 -/

/-- A stop: first and last day (inclusive); `saude` = imposed by the health authorities. -/
structure Stop where
  inicio : Date
  fim : Date
  saude : Bool
  deriving Repr

/-- Number of days of a stop. -/
def Stop.dias (s : Stop) : Nat := s.fim.toDays + 1 - s.inicio.toDays

/-- Source: Portaria 113/2020 [anexo] art. 7 n.º 1 (vigor 2020-11-02). Within 18 March – 31 December 2020. -/
def naJanela7 (s : Stop) : Bool :=
  decide ((⟨2020, 3, 18⟩ : Date) ≤ s.inicio) && decide (s.inicio ≤ s.fim) && decide (s.fim ≤ (⟨2020, 12, 31⟩ : Date))

/-- Started after the entry into force of the regulamento. -/
def posterior (s : Stop) : Bool := decide (entradaEmVigor ≤ s.inicio)

/-- Source: Portaria 113/2020 [anexo] art. 7 n.º 2 (vigor 2020-11-02). A stop counts: earlier stops only if ≥ 5
consecutive days. -/
def contada7 (s : Stop) : Bool := naJanela7 s && (posterior s || decide (5 ≤ s.dias))

/-- Facultative stop after entry into force (subject to n.º 3). -/
def facultativaPosterior (s : Stop) : Bool := posterior s && !s.saude

/-- Days that count towards the 60-day cap: counted stops not imposed by the health authorities (n.º 7). -/
def diasLimite7 (ss : List Stop) : Nat := ((ss.filter (fun s => contada7 s && !s.saude)).map Stop.dias).sum

/-- 5-day gap between consecutive stops (list order). -/
def intervalosOk : List Stop → Bool
  | a :: b :: rest => decide (a.fim.toDays + 6 ≤ b.inicio.toDays) && intervalosOk (b :: rest)
  | _ => true

/-- Source: Portaria 113/2020 [anexo] art. 7 n.º 1 (vigor 2020-11-02). Source: Portaria 113/2020 [anexo] art. 7
n.º 3 (vigor 2020-11-02). Source: Portaria 113/2020 [anexo] art. 7 n.º 7 (vigor 2020-11-02). All stops in the window;
facultative later stops ≥ 14 consecutive days with ≥ 5 days between them; ≤ 60 days in all, health stops excepted. -/
def art7Conforme (ss : List Stop) : Bool :=
  ss.all (fun s => naJanela7 s && (!facultativaPosterior s || decide (14 ≤ s.dias))) &&
    intervalosOk (ss.filter facultativaPosterior) && decide (diasLimite7 ss ≤ 60)

/-- Days to be compensated: all counted stops (health stops included). -/
def diasCompensaveis7 (ss : List Stop) : Nat := ((ss.filter contada7).map Stop.dias).sum

/-- Source: Portaria 113/2020 [anexo] art. 7 n.º 6 (vigor 2020-11-02). Source: Portaria 113/2020 [anexo] art. 7
n.º 7 (vigor 2020-11-02). Eligible when confirmed by the DGRM; approval also needs budget cover (n.º 7). -/
def paragemElegivel7 (ss : List Stop) (confirmadaDGRM enquadramentoOrcamental : Bool) : Bool :=
  art7Conforme ss && confirmadaDGRM && enquadramentoOrcamental

/-- Source: Portaria 113/2020 [anexo] art. 7 n.º 4 (vigor 2020-11-02). Notice to the DGRM in time: c) health stop,
10 working days from its start, or from the entry into force of the amendment if it began before; a) later stop,
3 working days in advance; b) stop already begun, 5 working days from the entry into force. -/
def notificacao7Atempada (isWorkingDay : Date → Bool) (vigorAlteracao : Date) (s : Stop) (aviso : Date) : Bool :=
  if s.saude then
    withinWD isWorkingDay 10 (if s.inicio < vigorAlteracao then vigorAlteracao else s.inicio) aviso
  else if posterior s then advanceWD isWorkingDay 3 aviso s.inicio
  else withinWD isWorkingDay 5 entradaEmVigor aviso

theorem sum_filter_le {α} (p q : α → Bool) (f : α → Nat) :
    ∀ l : List α, (∀ x ∈ l, p x = true → q x = true) →
      ((l.filter p).map f).sum ≤ ((l.filter q).map f).sum := by
  intro l
  induction l with
  | nil => simp
  | cons x xs ih =>
    intro h
    have ih' := ih (fun y hy => h y (List.mem_cons_of_mem _ hy))
    by_cases hp : p x = true
    · have hq := h x List.mem_cons_self hp
      simp [List.filter, hp, hq]; omega
    · by_cases hq : q x = true
      · simp [List.filter, hp, hq]; omega
      · simp [List.filter, hp, hq]; omega

theorem len_mul_le (P : Stop → Bool) :
    ∀ l : List Stop, (∀ s ∈ l, P s = true → 14 ≤ s.dias) →
      14 * (l.filter P).length ≤ ((l.filter P).map Stop.dias).sum := by
  intro l
  induction l with
  | nil => simp
  | cons x xs ih =>
    intro h
    have ih' := ih (fun s hs => h s (List.mem_cons_of_mem _ hs))
    by_cases hp : P x = true
    · have := h x (List.mem_cons_self) hp
      simp [List.filter, hp]; omega
    · simp [List.filter, hp]; omega

/-- With the 60-day cap and the 14-day minimum, at most 4 facultative stops after entry into force. -/
theorem art7_no_maximo_quatro_paragens (ss : List Stop) (h : art7Conforme ss = true) :
    (ss.filter facultativaPosterior).length ≤ 4 := by
  simp only [art7Conforme, Bool.and_eq_true, List.all_eq_true, decide_eq_true_eq] at h
  obtain ⟨⟨hall, _⟩, hcap⟩ := h
  have h14 : ∀ s ∈ ss, facultativaPosterior s = true → 14 ≤ s.dias := by
    intro s hs hf
    have := (hall s hs).2
    simp [hf] at this
    exact this
  have hsub : ((ss.filter facultativaPosterior).map Stop.dias).sum ≤ diasLimite7 ss := by
    apply sum_filter_le
    intro s hs hf
    have hw := (hall s hs).1
    simp only [facultativaPosterior, Bool.and_eq_true, Bool.not_eq_true'] at hf
    simp [contada7, hw, hf.1, hf.2]
  have := len_mul_le facultativaPosterior ss h14
  omega

/-! ## Art. 7-A — stops from 14 October 2020 -/

/-- Source: Portaria 113/2020 [anexo] art. 7-A n.º 1 a) (vigor 2020-12-15). Window 14 October – 31 December 2020,
or the end of the calamity / emergency if earlier. -/
def fimJanela7A (fimCalamidade : Option Date) : Date :=
  match fimCalamidade with
  | some d => if d < (⟨2020, 12, 31⟩ : Date) then d else ⟨2020, 12, 31⟩
  | none => ⟨2020, 12, 31⟩

/-- Source: Portaria 113/2020 [anexo] art. 7-A n.º 2 (vigor 2020-12-15). Counted: stops begun since 14 October of at
least 5 consecutive days, within the window. -/
def contada7A (fimCalamidade : Option Date) (s : Stop) : Bool :=
  decide ((⟨2020, 10, 14⟩ : Date) ≤ s.inicio) && decide (s.inicio ≤ s.fim) &&
    decide (s.fim ≤ fimJanela7A fimCalamidade) && decide (5 ≤ s.dias)

/-- Days counted under 7-A. -/
def dias7A (fimCalamidade : Option Date) (ss : List Stop) : Nat :=
  ((ss.filter (contada7A fimCalamidade)).map Stop.dias).sum

/-- Source: Portaria 113/2020 [anexo] art. 7-A n.º 1 (vigor 2020-12-15). Source: Portaria 113/2020 [anexo] art. 7-A
n.º 3 (vigor 2020-12-15). Caps: a) ≤ 30 days in the window; b) ≤ 60 days including stops previously supported under
this regime, except those due to COVID-19 illness (`anterioresNaoCovid`); n.º 3: stops after 10 December ≥ 5 days. -/
def art7AConforme (fimCalamidade : Option Date) (anterioresNaoCovid : Nat) (ss : List Stop) : Bool :=
  ss.all (fun s => !decide ((⟨2020, 12, 10⟩ : Date) < s.inicio) || decide (5 ≤ s.dias)) &&
    decide (dias7A fimCalamidade ss ≤ 30) && decide (anterioresNaoCovid + dias7A fimCalamidade ss ≤ 60)

/-- Source: Portaria 113/2020 [anexo] art. 7-A n.º 6 (vigor 2020-12-15). Source: Portaria 113/2020 [anexo] art. 7-A
n.º 7 (vigor 2020-12-15). Eligible when confirmed by the DGRM; no prior budget-confirmation request (art. 9 n.º 3)
but approval still needs budget cover. -/
def paragemElegivel7A (fimCalamidade : Option Date) (anterioresNaoCovid : Nat) (ss : List Stop)
    (confirmadaDGRM enquadramentoOrcamental : Bool) : Bool :=
  art7AConforme fimCalamidade anterioresNaoCovid ss && confirmadaDGRM && enquadramentoOrcamental

/-- Source: Portaria 113/2020 [anexo] art. 7-A n.º 4 (vigor 2020-12-15). a) stop begun before 2 November 2020:
notice by 9 November 2020 inclusive; b) stop after 1 November 2020: 3 working days in advance. -/
def notificacao7AAtempada (isWorkingDay : Date → Bool) (s : Stop) (aviso : Date) : Bool :=
  if s.inicio < (⟨2020, 11, 2⟩ : Date) then decide (aviso ≤ (⟨2020, 11, 9⟩ : Date))
  else advanceWD isWorkingDay 3 aviso s.inicio

theorem notif7A_particao (d : Date) :
    (d < (⟨2020, 11, 2⟩ : Date)) ↔ ¬ ((⟨2020, 11, 1⟩ : Date) < d) := by
  show d.key < Date.key ⟨2020, 11, 2⟩ ↔ ¬ Date.key ⟨2020, 11, 1⟩ < d.key
  simp only [Date.key]
  omega

/-- A vessel with 60 supported non-COVID days already cannot be supported for any day under 7-A. -/
theorem art7A_esgotado (fc : Option Date) (ss : List Stop) (h : art7AConforme fc 60 ss = true) :
    dias7A fc ss = 0 := by
  simp only [art7AConforme, Bool.and_eq_true, decide_eq_true_eq] at h
  omega

/-! ## Art. 8 and annex — amount of support -/

/-- Source: Portaria 113/2020 [anexo] art. Anexo (vigor 1900-01-01). `P = (R × C / 365*) × 0,80` per day,
`C = 0,26` for trawl (so `0,26 × 0,80 = 0,208`), 365 minus the closed-season days; total for `dias` stop days,
floored once to the cent. -/
def compFinanceira (rendimentoAnterior : Cents) (diasDefeso dias : Nat) : Cents :=
  rendimentoAnterior * 2080 * (dias : Int) / (10000 * ((365 - diasDefeso : Nat) : Int))

/-- Source: Portaria 113/2020 [anexo] art. 8 n.º 1 a) (vigor 2020-11-02). Owner's financial compensation, based on
the previous year's fishing income (subsidies excluded), computed per the annex. -/
def compensacaoArmador (rendimentoAnterior : Cents) (diasDefeso dias : Nat) : Cents :=
  compFinanceira rendimentoAnterior diasDefeso dias

/-- Source: Portaria 113/2020 [anexo] art. 8 n.º 1 b) (vigor 2020-11-02). Salary compensation: 21,5 €/day per crew
member for the stop period (paid to the owner, n.º 2). -/
def compSalarial (dias tripulantes : Nat) : Cents := 2150 * (dias : Int) * (tripulantes : Int)

/-- A full-year stop (365 − defeso days) yields 20,8 % of the previous year's income, not 80 %. -/
theorem compFinanceira_ano_inteiro (r : Cents) (defeso : Nat) (hd : defeso < 365) :
    compFinanceira r defeso (365 - defeso) = r * 208 / 1000 := by
  unfold compFinanceira
  generalize hn : ((365 - defeso : Nat) : Int) = n
  have hpos : 0 < 10 * n := by omega
  rw [show (2080 : Int) = 208 * 10 from rfl, show (10000 : Int) = 1000 * 10 from rfl]
  have h1 : r * (208 * 10) * n = (10 * n) * (r * 208) := by ac_rfl
  have h2 : (1000 * 10) * n = (10 * n) * 1000 := by ac_rfl
  rw [h1, h2, Int.mul_ediv_mul_of_pos _ _ hpos]

/-- Under the art. 7 cap (no health stops), the crew compensation is at most 1 290 € per crew member. -/
theorem compSalarial_art7_max (ss : List Stop) (t : Nat) (h : art7Conforme ss = true)
    (hs : ∀ s ∈ ss, s.saude = false) :
    compSalarial (diasCompensaveis7 ss) t ≤ 129000 * (t : Int) := by
  simp only [art7Conforme, Bool.and_eq_true, decide_eq_true_eq] at h
  have heq : diasCompensaveis7 ss = diasLimite7 ss := by
    unfold diasCompensaveis7 diasLimite7
    have hfilter : ss.filter contada7 = ss.filter (fun s => contada7 s && !s.saude) :=
      List.filter_congr (fun x hx => by simp [hs x hx])
    rw [hfilter]
  have hle : (2150 : Int) * (diasCompensaveis7 ss : Int) ≤ 129000 := by rw [heq]; omega
  exact Int.mul_le_mul_of_nonneg_right hle (by omega)

/-! ## Art. 10 — analysis and decision -/

/-- Source: Portaria 113/2020 [anexo] art. 10 n.º 1 (vigor 1900-01-01). The DRAP checks: a) the stop began as in the
application and art. 7 n.os 1-3; b) the requirements of arts. 5 and 6. -/
def parecerFavoravel (iniciadaConformeCandidatura art7_1a3 art5 art6 : Bool) : Bool :=
  iniciadaConformeCandidatura && art7_1a3 && art5 && art6

/-- Source: Portaria 113/2020 [anexo] art. 10 n.º 2 (vigor 1900-01-01). Failure to deliver requested documents, or
no reply within the deadline set, is a ground for refusal. -/
def fundamentoIndeferimento (solicitados entreguesNoPrazo : Bool) : Bool := solicitados && !entreguesNoPrazo

/-- Source: Portaria 113/2020 [anexo] art. 10 n.º 3 (vigor 1900-01-01). DRAP opinion within 15 working days of the
application. -/
def parecerAtempado (isWorkingDay : Date → Bool) (candidatura parecer : Date) : Bool :=
  withinWD isWorkingDay 15 candidatura parecer

/-- Source: Portaria 113/2020 [anexo] art. 10 n.º 7 (vigor 1900-01-01). Decision by the manager within 20 working
days of the application. -/
def decisaoAtempada (isWorkingDay : Date → Bool) (candidatura decisao : Date) : Bool :=
  withinWD isWorkingDay 20 candidatura decisao

/-! ## Art. 11 — acceptance -/

/-- Source: Portaria 113/2020 [anexo] art. 11 n.º 2 (vigor 1900-01-01). The approval lapses unless the acceptance term
is submitted within 30 working days, save a justified reason not attributable to the beneficiary accepted by the
manager. -/
def aprovacaoCaduca (isWorkingDay : Date → Bool) (notificacao : Date) (submissao : Option Date)
    (motivoJustificadoAceite : Bool) : Bool :=
  !motivoJustificadoAceite &&
    match submissao with
    | some d => !withinWD isWorkingDay 30 notificacao d
    | none => true

/-! ## Art. 12 — payment -/

/-- Source: Portaria 113/2020 [anexo] art. 12 n.º 1 a) (vigor 1900-01-01). First tranche: 75 % of the financial
compensation (floored to the cent) plus the whole salary compensation. -/
def primeiraPrestacao (fin sal : Cents) : Cents := fin * 75 / 100 + sal

/-- Source: Portaria 113/2020 [anexo] art. 12 n.º 1 b) (vigor 1900-01-01). Second tranche: the remaining 25 % of the
financial compensation, only after proof of payment of the crew by an accepted means. -/
inductive MeioPagamento
  | transferencia | chequeDepositado | chequeLevantado | outro
  deriving DecidableEq, Repr

/-- Source: Portaria 113/2020 [anexo] art. 12 n.º 1 b) (vigor 1900-01-01). Accepted proofs: i) bank transfer;
ii) non-endorsable cheque deposited in the crew member's account; iii) such cheque cashed by him. -/
def meioAceite : MeioPagamento → Bool
  | .outro => false
  | _ => true

/-- Source: Portaria 113/2020 [anexo] art. 12 n.º 1 b) (vigor 1900-01-01). Second tranche, if all crew payments are
proven by accepted means. -/
def segundaPrestacao (fin : Cents) (provas : List MeioPagamento) : Cents :=
  if provas.all meioAceite then fin - fin * 75 / 100 else 0

/-- Source: Portaria 113/2020 [anexo] art. 12 n.º 4 (vigor 1900-01-01). Source: Portaria 113/2020 [anexo] art. 12
n.º 5 (vigor 1900-01-01). Proof of the crew payments within 10 working days of receiving the first tranche, or within
an additional period granted on request when the delay is not attributable to the owner. -/
def comprovacaoAtempada (isWorkingDay : Date → Bool) (recebimento comprovacao : Date)
    (prazoAdicional : Option Date) : Bool :=
  withinWD isWorkingDay 10 recebimento comprovacao ||
    match prazoAdicional with
    | some d => decide (comprovacao ≤ d)
    | none => false

/-- The two tranches add up exactly to the whole support when the crew payments are proven. -/
theorem prestacoes_somam (fin sal : Cents) (provas : List MeioPagamento) (h : provas.all meioAceite = true) :
    primeiraPrestacao fin sal + segundaPrestacao fin provas = fin + sal := by
  simp only [primeiraPrestacao, segundaPrestacao, h, if_true]
  unfold Cents at *
  omega

end Law.Acts.Portaria_113_2020.P007
