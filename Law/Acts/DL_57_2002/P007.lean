import Law.Common
import Law.Urbanismo.RJUE

/-!
# DL 57/2002 (republished DL 168/97): installation, licensing, classification and sanctions of
# restaurants and drinking establishments

## Articles formalized
* DL 57/2002 [decreto] art. 2 (two-year extension of the adaptation period of existing establishments; alternative
  solutions).
* DL 57/2002 [anexo] arts. 4 (governador civil in the informação prévia), 6 (SNB opinion), 7 (governador civil in
  licensing), 8 (electrical opinion and electrical project), 9 (health authorities), 10 (SNB authorisation, tacit
  deferral), 12 (vistoria: deadline, commission, convocation, vetoes), 13 (alvará deadlines), 15 (alvará types,
  30-day averbamento notice), 18 (caducidade), 21 (classification vistoria), 22 (classification decision), 23
  (desclassification and works periods), 24 (recurso hierárquico commission), 31 (annual closure notice), 35 n.ºs 7–8
  (copy of the inspection report), 38 (contra-ordenações and coima frames), 39 (accessory sanctions), 40 (attempt and
  negligence), 42 (destination of coimas), 46 (register deadlines), 49 (existing establishments), 52 (pending cases).

## Modelling choices and readings
* Periods in days are nominal day numbers (`Nat`, start + n); the acts do not say how to count them and the counting
  rule is left to general law. Periods in years / months use `Law.Urbanismo.RJUE.addMonths` (same calendar day).
* Entry into force: decreto art. 6 ("dia imediatamente a seguir ao da sua publicação") with the publication date
  2002-03-11 shown in the DB header of the act, so 2002-03-12 (`entryIntoForce`).
* "Restaurant or drinking establishment" kind, dance space (anexo art. 1 n.º 3) and own pastry production (anexo
  art. 1 n.º 4, read from the DB) are the inputs that select which opinions are needed. Judgment calls (architectural
  or technical impossibility, "casos excepcionais", gravity of the infraction) are `Bool` inputs.
* Arts. 4 n.º 4 and 7 n.º 4: an opinion issued after the deadline is treated like no opinion (tacitly favourable).
* Art. 7 n.º 1 exemption ("salvo se já tiver sido emitido parecer favorável nos termos do artigo 4.º e ainda não
  tiver decorrido o prazo previsto no n.º 3"): two open points, both kept as parameters. (i) When the year is
  checked: at the filing of the licensing request (matching art. 4 n.º 3) or at the câmara's decision;
  `exempt7_timing_differs` shows the readings differ. (ii) Whether a tacitly favourable opinion (art. 4 n.º 4) was
  "emitido"; `exempt7_tacit_differs`. Under the filing-date reading the exemption coincides with the binding window
  of art. 4 n.º 3 (`exempt7_matches_binding4`).
* Arts. 6 n.º 4 and 9 n.º 4 make only an unfavourable opinion binding; arts. 7 and 8 require a favourable one.
  `grantAllowed` is a necessary condition for deferimento, not a sufficient one. Art. 9 n.º 1 mentions only the
  "pedido de licenciamento", so the health opinion is required only in licensing (not in autorização).
* Art. 18 n.º 1 a): the year runs from the emission of the alvará or, if it was not issued, from the end of the
  emission period; `startA_readings_differ` shows that the alternative "whichever is earlier" differs when the alvará
  is issued late.
* Art. 40: both reductions are applied if both apply (the text does not exclude it); limits are kept exact in sixths
  of a cent.
* Decreto art. 2 n.º 1: the extended deadline is two years from the entry into force of DL 57/2002 (literal reading);
  `extension_readings_differ` contrasts it with "original deadline + two years".

## Notes (not findings)
* Art. 38 n.ºs 2–5 (escudo amounts): the pairs are proportional to 1 000 € = 200 482$00 (printed in n.º 3) up to
  rounding, except the collective maximum of n.º 5, 30 000 € "ou 6001460$00": thirty times 200 482$00 is
  6 014 460$00 (`escudo_30000_slip`); 3 740,90 € "ou 750000$00" is also slightly off. The euro amounts are operative;
  drafting slips.
* Art. 38 n.º 1 c) cites "n.º 5 do artigo 13.º", but art. 13 has two numbers; the communication duty is in art. 14
  n.º 5 (read from the DB). The alínea describes the conduct in full, so no rule is lost.
* Art. 15 n.º 2 lists six closed types; an establishment with both a dance space and own pastry production fits none
  of them (`typeOf_none_iff`). It only affects what the alvará must state.
* Decreto art. 2 n.º 2 repeats anexo art. 49 n.º 3 in substance (`alternatives` encodes both).
* Art. 23 n.º 3: when the works need a municipal licence the period is the câmara's, without the 18 + 12 month cap
  of n.ºs 1–2 (`licensed_term_uncapped`).
* Art. 31: an establishment whose alvará issues after 1 October cannot lawfully close at any time in the following
  year (`late_notice_no_closure`).
* Art. 39 n.º 2: closure is available for alíneas n) and r) (frame of n.º 3) but not for h), i), j), l), u) (higher
  frame of n.º 4): eligibility for closure does not follow the coima frame (`closure_not_monotone_in_frame`).
* Art. 21–22: a late vistoria still counts as a vistoria, so the 15 days then run from it and the decision may come
  after day 60 (`late_vistoria_extends`).

## Findings
None.

## Left out
Art. 35 n.ºs 1–6 (allocation of inspection competences), art. 46 n.º 1 (register to be set by portaria), the content
of the opinions (rules of other acts and portarias), art. 39 n.º 4 b) choice of newspaper.
-/

namespace Law.Acts.DL_57_2002.P007

open Law
open Law.Urbanismo.RJUE (addMonths)

/-! ## Common inputs -/

/-- Source: DL 57/2002 [decreto] art. 6 (vigor 1900-01-01). Entry into force on the day after publication
(DR n.º 59/2002, Série I-A, 2002-03-11). -/
def entryIntoForce : Date := ⟨2002, 3, 12⟩

inductive Kind | restauracao | bebidas
  deriving DecidableEq, Repr

/-- An establishment (anexo art. 1 n.ºs 1–4). -/
structure Estab where
  kind : Kind
  /-- art. 1 n.º 3: rooms or spaces for dancing. -/
  danca : Bool
  /-- art. 1 n.º 4: own production of pastry, bread and ice cream (classe D). -/
  fabrico : Bool
  deriving DecidableEq, Repr

/-- Source: DL 57/2002 [anexo] art. 4 n.º 1 (vigor 1900-01-01). Scope of the governador civil's intervention (also
art. 7 n.º 1): every drinking establishment and every restaurant with a dance space. -/
def needsGovernor (e : Estab) : Bool := e.kind == .bebidas || e.danca

/-- An opinion that may have been received: day and whether favourable. -/
abbrev Received := Option (Nat × Bool)

/-- Effective sense of an opinion with tacit approval: received in time counts; late or missing counts as
favourable. -/
def effectiveTacit (deadline : Nat) : Received → Bool
  | some (d, fav) => if d ≤ deadline then fav else true
  | none => true

/-! ## Art. 4 — governador civil in the informação prévia -/

/-- Source: DL 57/2002 [anexo] art. 4 n.º 2 (vigor 1900-01-01). The governador civil has 30 days (instead of the
period of art. 19 n.º 8 of DL 555/99). -/
def govDeadline4 (consulted : Nat) : Nat := consulted + 30

/-- Source: DL 57/2002 [anexo] art. 4 n.º 4 (vigor 1900-01-01). No opinion within the period of n.º 2 counts as a
favourable opinion. -/
def govOpinion4 (consulted : Nat) (r : Received) : Bool := effectiveTacit (govDeadline4 consulted) r

/-- Source: DL 57/2002 [anexo] art. 4 n.º 3 (vigor 1900-01-01). The opinion binds a later licensing / authorisation
request filed within one year of the communication of the decision on the informação prévia. -/
def binding4 (communicated filed : Date) : Bool := decide (filed ≤ addMonths communicated 12)

/-! ## Art. 7 — governador civil in licensing -/

/-- Outcome of an earlier informação prévia under art. 4. -/
structure PriorIP where
  favourable : Bool
  /-- favourable only by silence (art. 4 n.º 4). -/
  tacit : Bool
  communicated : Date

/-- Source: DL 57/2002 [anexo] art. 7 n.º 1 (vigor 1900-01-01). Exemption from a new opinion when a favourable art. 4
opinion exists and the year of art. 4 n.º 3 has not run out at `checkDay` (filing day or decision day: a reading).
`tacitCounts`: whether a tacitly favourable opinion counts as "emitido". -/
def exempt7 (tacitCounts : Bool) (p : Option PriorIP) (checkDay : Date) : Bool :=
  match p with
  | some p => p.favourable && (!p.tacit || tacitCounts) && decide (checkDay ≤ addMonths p.communicated 12)
  | none => false

/-- Source: DL 57/2002 [anexo] art. 7 n.º 1 (vigor 1900-01-01). A favourable opinion of the governador civil is
needed for drinking establishments and restaurants with dance spaces, unless exempt. -/
def needsGovOpinion7 (e : Estab) (exempt : Bool) : Bool := needsGovernor e && !exempt

/-- Source: DL 57/2002 [anexo] art. 7 n.º 3 (vigor 1900-01-01). Opinion within 30 days of the request. -/
def govDeadline7 (requested : Nat) : Nat := requested + 30

/-- Source: DL 57/2002 [anexo] art. 7 n.º 4 (vigor 1900-01-01). Not received in time = favourable. -/
def govOpinion7 (requested : Nat) (r : Received) : Bool := effectiveTacit (govDeadline7 requested) r

/-- Under the filing-day reading, the exemption for an expressly favourable opinion is exactly the binding window of
art. 4 n.º 3. -/
theorem exempt7_matches_binding4 (tc : Bool) (comm filed : Date) :
    exempt7 tc (some ⟨true, false, comm⟩) filed = binding4 comm filed := by
  simp [exempt7, binding4]

/-- Filing within the year but decision after it: the exemption holds on the filing-day reading only. -/
theorem exempt7_timing_differs :
    let p : Option PriorIP := some ⟨true, false, ⟨2002, 6, 1⟩⟩
    exempt7 false p ⟨2003, 5, 20⟩ = true ∧ exempt7 false p ⟨2003, 7, 1⟩ = false := by
  decide

/-- A tacitly favourable art. 4 opinion exempts only if tacit opinions count as "emitido". -/
theorem exempt7_tacit_differs (comm d : Date) (h : d ≤ addMonths comm 12) :
    exempt7 true (some ⟨true, true, comm⟩) d = true ∧ exempt7 false (some ⟨true, true, comm⟩) d = false := by
  simp [exempt7, h]

/-- A late unfavourable opinion of the governador civil does not stop the licence. -/
theorem late_unfavourable_ignored (req d : Nat) (h : req + 30 < d) : govOpinion7 req (some (d, false)) = true := by
  simp [govOpinion7, effectiveTacit, govDeadline7]; omega

/-! ## Arts. 6, 8, 9 — other opinions; combined necessary condition -/

/-- Source: DL 57/2002 [anexo] art. 6 n.º 2 (vigor 1900-01-01). SNB opinion: art. 19 of DL 555/99 with the period of
its n.º 8 extended to 30 days. Same 30 days for the electrical (art. 8 n.º 2) and health (art. 9 n.º 2) opinions. -/
def opinionDeadline (consulted : Nat) : Nat := consulted + 30

/-- Senses of the opinions in a licensing / authorisation case. -/
structure Opinions where
  /-- art. 6: SNB. -/
  snb : Bool
  /-- art. 7: governador civil (effective sense, see `govOpinion7`). -/
  gov : Bool
  /-- art. 8: electrical entity. -/
  elec : Bool
  /-- art. 9: health authority. -/
  saude : Bool

/-- Source: DL 57/2002 [anexo] art. 6 n.ºs 1 e 4 (vigor 1900-01-01). SNB opinion required; binding when unfavourable.
Source: DL 57/2002 [anexo] art. 8 n.º 1 (vigor 1900-01-01). Favourable electrical opinion for art. 1 n.º 4
establishments. Source: DL 57/2002 [anexo] art. 9 n.ºs 1 e 4 (vigor 1900-01-01). Health opinion in licensing,
binding when unfavourable. Necessary condition for the câmara to grant the works licence / authorisation. -/
def grantAllowed (e : Estab) (licenciamento exempt7 : Bool) (o : Opinions) : Bool :=
  o.snb && (!needsGovOpinion7 e exempt7 || o.gov) && (!e.fabrico || o.elec) && (!licenciamento || o.saude)

/-- For a plain restaurant in an autorização procedure, only the SNB opinion can block. -/
theorem plain_restaurant_autorizacao (ex : Bool) (o : Opinions) :
    grantAllowed ⟨.restauracao, false, false⟩ false ex o = o.snb := by
  cases o; simp [grantAllowed, needsGovOpinion7, needsGovernor]

/-- An unfavourable SNB opinion always blocks. -/
theorem snb_unfavourable_blocks (e : Estab) (l ex : Bool) (o : Opinions) (h : o.snb = false) :
    grantAllowed e l ex o = false := by
  simp [grantAllowed, h]

inductive ElecEntity | associacaoInspectora | delegacaoRegional
  deriving DecidableEq, Repr

/-- Source: DL 57/2002 [anexo] art. 8 n.º 1 (vigor 1900-01-01). Competent entity: the inspecting association for
private-service installations of 5.ª categoria, the regional delegations for all others. -/
def elecEntity (cat5Particular : Bool) : ElecEntity :=
  if cat5Particular then .associacaoInspectora else .delegacaoRegional

/-- Source: DL 57/2002 [anexo] art. 8 n.º 4 (vigor 1900-01-01). The electrical project must be filed with the
architecture project, except for 5.ª categoria installations under 50 kVA (power given in VA). -/
def elecProjectRequired (cat5 : Bool) (powerVA : Nat) : Bool := !(cat5 && decide (powerVA < 50000))

/-! ## Art. 10 — SNB authorisation of works -/

/-- Source: DL 57/2002 [anexo] art. 10 n.º 1 (vigor 1900-01-01). Works of art. 6 n.º 1 a) and b) of DL 555/99 need
SNB authorisation. -/
def needsSnbAuth (works6_1ab : Bool) : Bool := works6_1ab

/-- Source: DL 57/2002 [anexo] art. 10 n.º 3 (vigor 1900-01-01). Authorised at day `t`: an express decision within 15
days of receipt of the documents counts from its day; otherwise the request is tacitly granted after day 15. -/
def snbAuthorised (receipt t : Nat) (decision : Received) : Bool :=
  match decision with
  | some (d, ok) => if d ≤ receipt + 15 then decide (d ≤ t) && ok
                    else decide (receipt + 15 < t)
  | none => decide (receipt + 15 < t)

/-- Without any answer, works started after day 15 are authorised (so art. 38 n.º 1 b) cannot apply). -/
theorem snb_silence_authorises (r t : Nat) (h : r + 15 < t) : snbAuthorised r t none = true := by
  simp [snbAuthorised, h]

/-! ## Art. 12 — vistoria for the use licence -/

/-- Source: DL 57/2002 [anexo] art. 12 n.º 1 (vigor 1900-01-01). Vistoria within 30 days of the art. 11 n.º 1
request. -/
def vistoriaDeadline (request : Nat) : Nat := request + 30

/-- Source: DL 57/2002 [anexo] art. 12 n.º 2 (vigor 1900-01-01). Voting members: three municipal technicians, health
delegate, SNB, electrical representative (art. 1 n.º 4 establishments only), FERECA, and another employers'
association if the applicant asks. -/
def vistoriaCommission (fabrico extraAssoc : Bool) : Nat :=
  3 + 1 + 1 + (if fabrico then 1 else 0) + 1 + (if extraAssoc then 1 else 0)

theorem vistoriaCommission_range (f a : Bool) : 6 ≤ vistoriaCommission f a ∧ vistoriaCommission f a ≤ 8 := by
  cases f <;> cases a <;> decide

/-- Source: DL 57/2002 [anexo] art. 12 n.º 2 a) (vigor 1900-01-01). At least two of the three municipal technicians
must be qualified to sign the corresponding projects. -/
def techniciansOk (qualified : Nat) : Bool := decide (2 ≤ qualified ∧ qualified ≤ 3)

/-- Source: DL 57/2002 [anexo] art. 12 n.º 4 (vigor 1900-01-01). Convocation at least eight days before (also art. 21
n.º 5 and art. 24 n.º 4). -/
def convocationOk (sent meeting : Nat) : Bool := decide (sent + 8 ≤ meeting)

/-- Votes of the members with a veto (b, c, d): `none` = absent or no reasoned unfavourable vote. -/
structure Vetoes where
  saude : Option Bool
  snb : Option Bool
  elec : Option Bool

/-- Source: DL 57/2002 [anexo] art. 12 n.ºs 5 e 7 (vigor 1900-01-01). The use licence cannot be granted if the
report is unfavourable or one of b), c), d) casts a reasoned unfavourable vote; absences do not prevent it. -/
def useLicenceAllowed (autoFavourable : Bool) (v : Vetoes) : Bool :=
  autoFavourable && v.saude != some false && v.snb != some false && v.elec != some false

theorem absent_vetoes_irrelevant (a : Bool) : useLicenceAllowed a ⟨none, none, none⟩ = a := by
  cases a <;> rfl

theorem single_veto_blocks (v : Vetoes) (h : v.snb = some false) : useLicenceAllowed true v = false := by
  simp [useLicenceAllowed, h]

/-! ## Arts. 13, 15, 46 — alvará and register deadlines -/

/-- Source: DL 57/2002 [anexo] art. 13 n.º 1 (vigor 1900-01-01). The alvará is issued within 30 days of receipt of
the request. -/
def alvaraDeadline (request : Nat) : Nat := request + 30

/-- Source: DL 57/2002 [anexo] art. 13 n.º 2 (vigor 1900-01-01). Notice by registered mail within eight days of the
decision. -/
def alvaraNoticeDeadline (decision : Nat) : Nat := decision + 8

theorem alvara_notice_bound (req dec : Nat) (h : dec ≤ alvaraDeadline req) :
    alvaraNoticeDeadline dec ≤ req + 38 := by
  simp [alvaraNoticeDeadline, alvaraDeadline] at *; omega

inductive AlvaraType | rest | restDanca | restFabrico | beb | bebDanca | bebFabrico
  deriving DecidableEq, Repr

/-- Source: DL 57/2002 [anexo] art. 15 n.º 2 (vigor 1900-01-01). The six types of alvará. -/
def typeOf (e : Estab) : Option AlvaraType :=
  match e.kind, e.danca, e.fabrico with
  | .restauracao, false, false => some .rest
  | .restauracao, true, false => some .restDanca
  | .restauracao, false, true => some .restFabrico
  | .bebidas, false, false => some .beb
  | .bebidas, true, false => some .bebDanca
  | .bebidas, false, true => some .bebFabrico
  | _, true, true => none

/-- The closed list leaves out exactly the establishments with both a dance space and own production. -/
theorem typeOf_none_iff (e : Estab) : typeOf e = none ↔ (e.danca = true ∧ e.fabrico = true) := by
  rcases e with ⟨k, d, f⟩; cases k <;> cases d <;> cases f <;> simp [typeOf]

/-- Source: DL 57/2002 [anexo] art. 15 n.º 3 (vigor 1900-01-01). Changes to any element of the alvará must be
communicated to the câmara within 30 days. Source: DL 57/2002 [anexo] art. 46 n.ºs 2 e 3 (vigor 1900-01-01). Same 30
days for changes to the central register and for the câmara to send a copy of the alvará to the DGT. -/
def notice30 (event : Nat) : Nat := event + 30

/-! ## Art. 18 — caducidade -/

structure Status18 where
  emission : Option Date
  /-- end of the art. 13 n.º 1 period for issuing the alvará. -/
  termEnd : Date
  opened : Option Date
  closedSince : Option Date
  closedForWorks : Bool
  differentUse : Bool
  lacksMinimum : Bool

/-- Start of the year of art. 18 n.º 1 a): emission of the alvará, or the end of the emission period if not issued. -/
def startA (s : Status18) : Date := s.emission.getD s.termEnd

/-- Alternative reading: whichever is earlier. -/
def startAEarlier (s : Status18) : Date :=
  match s.emission with
  | some d => if d ≤ s.termEnd then d else s.termEnd
  | none => s.termEnd

/-- Source: DL 57/2002 [anexo] art. 18 n.º 1 (vigor 1900-01-01). Lapse at `today`: a) not opened within one year;
b) closed for more than a year, except for works; c) different use; d) minimum requirements not met. -/
def lapsed (s : Status18) (today : Date) : Bool :=
  let lim := addMonths (startA s) 12
  let a := decide (lim < today) && (match s.opened with | some o => decide (lim < o) | none => true)
  let b := match s.closedSince with
    | some c => !s.closedForWorks && decide (addMonths c 12 < today)
    | none => false
  a || b || s.differentUse || s.lacksMinimum

/-- Alvará issued late: the two readings of the start of the year differ. -/
theorem startA_readings_differ :
    let s : Status18 := ⟨some ⟨2003, 3, 1⟩, ⟨2003, 1, 31⟩, none, none, false, false, false⟩
    startA s ≠ startAEarlier s := by decide

/-- Closure for works never makes the licence lapse under b). -/
theorem date_le_iff (a b : Date) : a ≤ b ↔ a.key ≤ b.key := Iff.rfl
theorem date_lt_iff (a b : Date) : a < b ↔ a.key < b.key := Iff.rfl

theorem works_closure_safe (s : Status18) (t o : Date) (hw : s.closedForWorks = true)
    (hu : s.differentUse = false) (hm : s.lacksMinimum = false) (ho : s.opened = some o)
    (hin : o ≤ addMonths (startA s) 12) :
    lapsed s t = false := by
  have hk : ¬ (addMonths (startA s) 12 < o) := by
    rw [date_lt_iff]; rw [date_le_iff] at hin; omega
  unfold lapsed
  cases hc : s.closedSince <;> simp [hw, hu, hm, ho, hk]

/-! ## Arts. 21–24 — classification -/

/-- Source: DL 57/2002 [anexo] art. 21 n.º 2 (vigor 1900-01-01). Classification vistoria within 45 days of the proof
of payment of the fees. -/
def classVistoriaDeadline (paid : Nat) : Nat := paid + 45

/-- Source: DL 57/2002 [anexo] art. 21 n.º 3 (vigor 1900-01-01). Commission: three DGT technicians, regional/local
tourism body, FERECA, another association if requested. -/
def classCommission (extraAssoc : Bool) : Nat := 3 + 1 + 1 + (if extraAssoc then 1 else 0)

/-- Source: DL 57/2002 [anexo] art. 22 (vigor 1900-01-01). Decision within 15 days of the vistoria or, without one,
of the end of the period for it. -/
def classDecisionDeadline (paid : Nat) (vistoria : Option Nat) : Nat :=
  vistoria.getD (classVistoriaDeadline paid) + 15

theorem class_decision_by_60 (paid : Nat) (v : Option Nat) (h : ∀ x, v = some x → x ≤ paid + 45) :
    classDecisionDeadline paid v ≤ paid + 60 := by
  cases v with
  | none => simp [classDecisionDeadline, classVistoriaDeadline]
  | some x => have := h x rfl; simp [classDecisionDeadline]; omega

theorem late_vistoria_extends (paid x : Nat) (h : paid + 45 < x) :
    paid + 60 < classDecisionDeadline paid (some x) := by
  simp [classDecisionDeadline]; omega

/-- Source: DL 57/2002 [anexo] art. 23 n.ºs 1 b) e 2 (vigor 1900-01-01). Period fixed by the DGT for the works: at
most 18 months, extendable on request by at most 12 months in exceptional, reasoned cases. -/
def worksTermOk (fixed ext : Nat) (exceptional requested : Bool) : Bool :=
  decide (fixed ≤ 18) && decide (ext ≤ (if exceptional && requested then 12 else 0))

/-- Source: DL 57/2002 [anexo] art. 23 n.º 3 (vigor 1900-01-01). If the works need a municipal licence the period is
the one fixed by the câmara in the alvará. Months. -/
def worksTerm (needsLicence : Bool) (fixed ext camara : Nat) : Nat :=
  if needsLicence then camara else fixed + ext

theorem works_term_max30 (f e c : Nat) (x r : Bool) (h : worksTermOk f e x r = true) :
    worksTerm false f e c ≤ 30 := by
  simp [worksTermOk, worksTerm] at *; split at h <;> omega

theorem licensed_term_uncapped (f e c : Nat) : worksTerm true f e c = c := rfl

/-- Source: DL 57/2002 [anexo] art. 23 n.ºs 1 b) e 4 (vigor 1900-01-01). Grounds: desclassification is possible when
the works are not done by the end of the period; temporary closure when minimum requirements fail. -/
def mayDeclassify (assumptionsChanged worksDone : Bool) (monthsElapsed term : Nat) : Bool :=
  assumptionsChanged || (!worksDone && decide (term < monthsElapsed))

/-- Source: DL 57/2002 [anexo] art. 24 n.ºs 2 e 3 (vigor 1900-01-01). Appeal commission of five members; opinion
within 45 days of the order constituting it. -/
def appealCommission : Nat := 1 + 2 + 1 + 1

def appealOpinionDeadline (order : Nat) : Nat := order + 45

/-! ## Art. 31 — annual closure -/

structure ClosureNotice where
  sent : Date
  /-- year of the intended closure. -/
  year : Nat
  isClosed : Date → Bool

/-- Source: DL 57/2002 [anexo] art. 31 (vigor 1900-01-01). Open all year unless the operator communicated by
1 October of the previous year the period of closure. -/
def closureLawful (n : Option ClosureNotice) (d : Date) : Bool :=
  match n with
  | some n => decide (n.sent ≤ ⟨n.year - 1, 10, 1⟩) && n.year == d.y && n.isClosed d
  | none => false

theorem oct1_inclusive (y : Nat) (d : Date) (f : Date → Bool) (hy : d.y = y + 1) (hf : f d = true) :
    closureLawful (some ⟨⟨y, 10, 1⟩, y + 1, f⟩) d = true ∧
    closureLawful (some ⟨⟨y, 10, 2⟩, y + 1, f⟩) d = false := by
  simp only [closureLawful, hy, hf, date_le_iff, Date.key, Nat.add_sub_cancel]
  constructor <;> simp

/-- An operator who cannot notify before 2 October of year y (e.g. alvará issued later) cannot close in y + 1. -/
theorem late_notice_no_closure (n : ClosureNotice) (d : Date) (y : Nat) (hy : d.y = y + 1)
    (hs : (⟨y, 10, 1⟩ : Date) < n.sent) : closureLawful (some n) d = false := by
  rw [date_lt_iff] at hs
  simp only [closureLawful]
  by_cases h : n.year = d.y
  · have : ¬ n.sent ≤ ⟨n.year - 1, 10, 1⟩ := by
      rw [date_le_iff]; simp only [Date.key] at *; rw [h, hy]; omega
    simp [this]
  · simp [h]

/-! ## Art. 35 — inspection reports -/

/-- Source: DL 57/2002 [anexo] art. 35 n.ºs 7 e 8 (vigor 1900-01-01). When the inspection was requested by the
tourism bodies, FERECA or employers' associations, a copy of the report is due to them within eight days. -/
def reportCopyDeadline (requestedByAssoc : Bool) (done : Nat) : Option Nat :=
  if requestedByAssoc then some (done + 8) else none

/-! ## Arts. 38–40 — contra-ordenações -/

inductive Who | sing | col
  deriving DecidableEq, Repr

/-- Alíneas of art. 38 n.º 1. -/
def alineas : List Char :=
  ['a','b','c','d','e','f','g','h','i','j','l','m','n','o','p','q','r','s','t','u']

/-- Source: DL 57/2002 [anexo] art. 38 n.ºs 2 a 5 (vigor 1900-01-01). Number of art. 38 that sets the frame of each
alínea of n.º 1. -/
def frameNo (c : Char) : Option Nat :=
  if c ∈ ['c','f','s'] then some 2
  else if c ∈ ['a','d','e','m','n','p','q','r','t'] then some 3
  else if c ∈ ['h','i','j','l','o','u'] then some 4
  else if c ∈ ['b','g'] then some 5
  else none

structure Frame where
  lo : Nat
  hi : Nat
  deriving DecidableEq, Repr

/-- Source: DL 57/2002 [anexo] art. 38 n.ºs 2 a 5 (vigor 1900-01-01). Coima frames in cents (euro amounts). -/
def frame : Nat → Who → Frame
  | 2, .sing => ⟨5000, 25000⟩
  | 2, .col => ⟨12500, 125000⟩
  | 3, .sing => ⟨12500, 100000⟩
  | 3, .col => ⟨50000, 500000⟩
  | 4, .sing => ⟨25000, 250000⟩
  | 4, .col => ⟨125000, 1500000⟩
  | 5, .sing => ⟨50000, 374090⟩
  | 5, .col => ⟨250000, 3000000⟩
  | _, _ => ⟨0, 0⟩

/-- Every alínea of n.º 1 has exactly one frame: the lists of n.ºs 2–5 are disjoint and cover a)–u). -/
theorem frames_partition :
    (alineas.all fun c => (frameNo c).isSome) ∧
    (alineas.filter fun c => c ∈ ['c','f','s']).length +
    (alineas.filter fun c => c ∈ ['a','d','e','m','n','p','q','r','t']).length +
    (alineas.filter fun c => c ∈ ['h','i','j','l','o','u']).length +
    (alineas.filter fun c => c ∈ ['b','g']).length = alineas.length := by decide

/-- Frames are non-empty and grow with the number (n.º 2 < 3 < 4 < 5) and from individual to company. -/
theorem frames_monotone :
    (∀ n ∈ [2,3,4,5], ∀ w ∈ [Who.sing, .col], (frame n w).lo ≤ (frame n w).hi) ∧
    (∀ n ∈ [2,3,4], ∀ w ∈ [Who.sing, .col],
      (frame n w).lo < (frame (n+1) w).lo ∧ (frame n w).hi < (frame (n+1) w).hi) ∧
    (∀ n ∈ [2,3,4,5], (frame n .sing).lo < (frame n .col).lo ∧ (frame n .sing).hi < (frame n .col).hi) := by
  decide

/-- Escudo amounts printed in art. 38 n.º 5, with the conversion 1 000 € = 200 482$00 printed in n.º 3: the
collective maximum 30 000 € is given as 6 001 460$00, but 30 × 200 482 = 6 014 460. -/
theorem escudo_30000_slip : 30 * 200482 ≠ 6001460 ∧ 30 * 200482 = 6014460 ∧ 2500 * 200482 = 1000 * 501205 := by
  decide

/-- Source: DL 57/2002 [anexo] art. 38 n.º 6 (vigor 1900-01-01). Alíneas whose attempt is punishable. -/
def attemptPunishable (c : Char) : Bool := c ∈ ['b','e','f','g','h','i','j','l','r','s','t']

/-- Source: DL 57/2002 [anexo] art. 40 (vigor 1900-01-01). Attempt: limits reduced to one third; negligence: to one
half (art. 38 n.º 7: negligence always punishable). Result in sixths of a cent, exact. -/
def reduce6 (x : Nat) (attempt negl : Bool) : Nat :=
  x * 6 / ((if attempt then 3 else 1) * (if negl then 2 else 1))

/-- Source: DL 57/2002 [anexo] art. 38 n.ºs 6 e 7 (vigor 1900-01-01). Effective frame in sixths of a cent; `none`
when the alínea is unknown or the attempt is not punishable. -/
def effFrame (c : Char) (w : Who) (attempt negl : Bool) : Option Frame :=
  match frameNo c with
  | none => none
  | some n =>
    if attempt && !attemptPunishable c then none
    else let f := frame n w; some ⟨reduce6 f.lo attempt negl, reduce6 f.hi attempt negl⟩

theorem reduce6_exact (x : Nat) (a n : Bool) :
    reduce6 x a n * ((if a then 3 else 1) * (if n then 2 else 1)) = x * 6 := by
  cases a <;> cases n <;> simp [reduce6] <;> omega

theorem reduce6_mono (x y : Nat) (a n : Bool) (h : x ≤ y) : reduce6 x a n ≤ reduce6 y a n := by
  unfold reduce6; exact Nat.div_le_div_right (Nat.mul_le_mul_right 6 h)

/-- Attempt of alínea m) (art. 31 closure without notice) is not punishable. -/
theorem attempt_m_unpunished (w : Who) (n : Bool) : effFrame 'm' w true n = none := by
  cases n <;> rfl

/-! ## Art. 39 — accessory sanctions -/

/-- Source: DL 57/2002 [anexo] art. 39 n.º 1 b) (vigor 1900-01-01). Interdiction for up to two years (months). -/
def interdictionOk (months : Nat) : Bool := decide (months ≤ 24)

/-- Source: DL 57/2002 [anexo] art. 39 n.º 2 (vigor 1900-01-01). Closure only for alíneas b), g), n), o), r) of
art. 38 n.º 1, or in the cases of the other acts and regulations listed (`otherBasis`). -/
def closureAvailable (c : Char) (otherBasis : Bool) : Bool := c ∈ ['b','g','n','o','r'] || otherBasis

/-- Source: DL 57/2002 [anexo] art. 39 n.ºs 4 a) e 5 (vigor 1900-01-01). Publicity: posting for 30 days; the
published copy may not exceed A6. -/
def publicityOk (postingDays : Nat) (sizeWithinA6 : Bool) : Bool := decide (postingDays = 30) && sizeWithinA6

theorem closure_not_monotone_in_frame :
    frameNo 'n' = some 3 ∧ closureAvailable 'n' false = true ∧
    frameNo 'h' = some 4 ∧ closureAvailable 'h' false = false := by decide

/-! ## Art. 42 — destination of coimas -/

/-- Source: DL 57/2002 [anexo] art. 42 n.º 1 (vigor 1900-01-01). Coimas applied by the DGT: 60 % State, 40 % DGT
(units of 10⁻⁵ cent). -/
def dgtSplit (total : Cents) : Int × Int := (scaled total 60000, scaled total 40000)

/-- Source: DL 57/2002 [anexo] art. 42 n.º 2 (vigor 1900-01-01). Coimas applied by the câmaras go wholly to the
municipality. -/
def municipalShare (total : Cents) : Cents := total

theorem dgtSplit_sum (t : Cents) : (dgtSplit t).1 + (dgtSplit t).2 = t * 100000 := by
  simp [dgtSplit, scaled]; omega

/-! ## Art. 49 and decreto art. 2 — existing establishments -/

/-- Source: DL 57/2002 [anexo] art. 49 n.º 2 (vigor 1900-01-01). Existing establishments must meet the requirements
within two years of the entry into force of the regulation of art. 1 n.º 5 (date not in the text: parameter). -/
def adaptDeadline (regulationInForce : Date) : Date := addMonths regulationInForce 24

/-- Source: DL 57/2002 [decreto] art. 2 n.º 1 (vigor 1900-01-01). The period of art. 49 n.º 2 is extended by two more
years counted from the entry into force of DL 57/2002. -/
def extendedDeadline : Date := addMonths entryIntoForce 24

theorem extendedDeadline_eq : extendedDeadline = ⟨2004, 3, 12⟩ := by decide

/-- "Original deadline + two years" gives another day unless the original deadline fell on 2002-03-12. -/
theorem extension_readings_differ :
    addMonths (adaptDeadline ⟨2001, 1, 1⟩) 24 ≠ extendedDeadline := by decide

/-- Who assesses alternative solutions. -/
inductive Assessor | camara | dgt
  deriving DecidableEq, Repr

/-- Source: DL 57/2002 [decreto] art. 2 n.º 2 (vigor 1900-01-01). Source: DL 57/2002 [anexo] art. 49 n.º 3
(vigor 1900-01-01). If the requirements cannot be fully met for architectural or technical reasons, the holder must
propose alternative solutions, assessed by the DGT for classified, typical or tourist-interest establishments, by the
câmara otherwise. -/
def alternatives (cannotComply touristic : Bool) : Option Assessor :=
  if cannotComply then some (if touristic then .dgt else .camara) else none

/-! ## Art. 52 — pending cases -/

/-- Source: DL 57/2002 [anexo] art. 52 n.º 2 (vigor 1900-01-01). The câmara must consult the governo civil within
eight days of the entry into force. -/
def pendingConsultDeadline : Date := Date.addDays entryIntoForce 8

theorem pendingConsultDeadline_eq : pendingConsultDeadline = ⟨2002, 3, 20⟩ := by decide +kernel

/-- Source: DL 57/2002 [anexo] art. 52 n.º 2 (vigor 1900-01-01). The municipal decision period is suspended from the
consultation until receipt of the opinion or the end of its period (30 days, art. 7 n.º 3). Days added. -/
def pendingSuspension (consult : Nat) (receipt : Option Nat) : Nat :=
  (match receipt with
   | some r => min r (govDeadline7 consult)
   | none => govDeadline7 consult) - consult

theorem pendingSuspension_le30 (c : Nat) (r : Option Nat) : pendingSuspension c r ≤ 30 := by
  cases r <;> simp [pendingSuspension, govDeadline7] <;> omega

end Law.Acts.DL_57_2002.P007
