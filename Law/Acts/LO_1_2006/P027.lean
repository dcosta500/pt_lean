import Law.Common
import Law.Eleicoes.PresidenteRegioes
import Law.Prazos.Counting

/-!
# LO 1/2006 (Lei eleitoral da Assembleia Legislativa da Madeira) — batch 027:
# decreto arts. 122, 125, 132, 135–143, 145–156

Formalized (text read from `data/dre.sqlite3`, all vigor 1900-01-01):
* art. 122: the CNE publishes the official results map within 8 days of receiving the acta de
  apuramento geral, in the DR 1.ª série and the JORAM 1.ª série, with the six items a)–f) → `mapOk`.
* art. 125: the TC appeal chain in hours (24 h from the edital of art. 119; 24 h for answers after an
  "imediata" notification; plenary decision within 48 h) → `appealDecisionDeadline`, `appeal_chain`.
* art. 132: prescription of electoral offences, 1 year from the act → `prescribed`; compared with the
  Código Penal art. 118 n.º 1 (re-stated locally) in `electoral_prescription_shorter`.
* arts. 135–137, 141–143, 145–156: each crime as a function of its elements (`Bool` inputs for the
  facts and for judgment terms such as "francamente desactualizada") returning the frame, using
  `Pen` of `Law.Eleicoes.PresidenteRegioes` (prison in months, "até N" with the CP minimum of 1 month;
  fine in euros; `hi = 0` = no prison). Art. 152 is a coima (`coima152`), not a criminal fine.
* art. 138: coimas for radio (37 500 – 125 000 €) and TV (125 000 – 250 000 €) per infraction of
  arts. 65.º/66.º, applied by the CNE → `coima138`.
* arts. 139–140: suspension of airtime (grounds n.º 1 a)–b); graded 1 day … remaining campaign days;
  all stations) and its procedure (MP request; 24 h to contest; TC decides "no prazo de um dia")
  → `suspensionOk`, `suspensionDecision`.

Readings / modelling:
* Art. 135 applies only to the persons of art. 60.º and only from the publication of the decree
  marking the election (art. 60.º n.º 4, read from the DB); art. 137 likewise from the decree (art. 76.º).
* Art. 140 n.º 4 "decide no prazo de um dia" is read as running from the end of the 24 h contest
  period; the time taken by "imediatamente" acts is a parameter `g`.
* Art. 147 n.º 2 conduct (propaganda at the polls on election day) is also n.º 1 conduct; n.º 2 is
  treated as the special provision (`art147` returns the n.º 2 frame then) — `art147_special_dominates`.
* Art. 155 n.º 2 adds prison to the n.º 1 fine ("também").

Notes (not findings):
* `electoral_prescription_shorter`: art. 132 (1 year) is shorter than the CP art. 118 n.º 1 period
  (2 or 5 years) for every frame of this batch — a deliberate special rule.
* `frames_match_PresidenteRegioes`: every crime frame here agrees with `madeiraFrames` in
  `Law/Eleicoes/PresidenteRegioes.lean` (155 n.º 2 there holds only the added prison).
* `suspension_needs_time`: a suspension decided when fewer than one campaign day remains cannot
  be graded at all (art. 139 n.º 2 range empty); with the art. 140 deadlines a request made in the
  last 2 days + `g` hours of the campaign may come too late.
* Art. 152 imposes a "coima" inside the section on crimes (Secção III); modelled as a coima.
* Art. 138 n.º 1: radio maximum equals TV minimum (125 000 €) — see `coima_regional_touch` in the
  imported module.
* Art. 139 n.º 3 (suspension independent of civil/criminal liability) and art. 154's nullity of the
  sanction and automatic readmission are encoded as outputs, not further analysed.

Findings: none.
-/

namespace Law.Acts.LO_1_2006.P027

open Law.Eleicoes.PresidenteRegioes

/-! ## Art. 122 — official results map -/

/-- Items a)–f) of the map. -/
structure ResultsMap where
  registered : Bool       -- a) eleitores inscritos
  voters : Bool           -- b) votantes
  blankNull : Bool        -- c) votos em branco e nulos
  votesWithPct : Bool     -- d) votos e percentagem por partido/coligação
  seats : Bool            -- e) mandatos por partido/coligação
  namesElected : Bool     -- f) nomes dos deputados eleitos
  inDR1 : Bool            -- published in DR 1.ª série
  inJORAM1 : Bool         -- published in JORAM 1.ª série

/-- Source: LO 1/2006 [decreto] art. 122 (vigor 1900-01-01). CNE map published "nos oito dias
subsequentes à recepção da acta de apuramento geral" in both gazettes, with items a)–f). Days. -/
def mapOk (receipt publication : Nat) (m : ResultsMap) : Bool :=
  decide (receipt ≤ publication ∧ publication ≤ receipt + 8) &&
  m.registered && m.voters && m.blankNull && m.votesWithPct && m.seats && m.namesElected &&
  m.inDR1 && m.inJORAM1

/-! ## Art. 125 — appeal to the Tribunal Constitucional (hours) -/

/-- Source: LO 1/2006 [decreto] art. 125 n.º 1 (vigor 1900-01-01). Appeal within 24 h of the
afixação of the art. 119 edital (filing by e-mail/fax allowed, art. 35 n.º 3). -/
def appealInTime (edital filing : Nat) : Bool := decide (edital ≤ filing ∧ filing ≤ edital + 24)

/-- Source: LO 1/2006 [decreto] art. 125 n.ºs 2–3 (vigor 1900-01-01). Notification "imediatamente"
(taking `g` hours) after filing, 24 h to answer, plenary decision "nas quarenta e oito horas
subsequentes ao termo do prazo" → latest decision hour. -/
def appealDecisionDeadline (filing g : Nat) : Nat := filing + g + 24 + 48

/-- The whole chain ends at most 96 h + `g` after the edital. -/
theorem appeal_chain (edital filing g : Nat) (h : appealInTime edital filing = true) :
    appealDecisionDeadline filing g ≤ edital + 96 + g := by
  unfold appealInTime at h; unfold appealDecisionDeadline
  simp only [decide_eq_true_eq] at h; omega

/-! ## Art. 132 — prescription -/

/-- Source: LO 1/2006 [decreto] art. 132 (vigor 1900-01-01). "prescreve no prazo de um ano a contar
da prática do facto punível".

Source: DL 47344/1966 [anexo] arts. 279 c) and 296 (vigor 1900-01-01). The period lasts until
24:00 of the corresponding day. -/
def prescribed (actDay today : Date) : Bool :=
  decide (Law.Prazos.addMonths actDay 12 < today)

/-- The year from 1 March 2023 ends on 1 March 2024, 366 days later. -/
example :
    prescribed ⟨2023, 3, 1⟩ ⟨2024, 3, 1⟩ = false ∧ prescribed ⟨2023, 3, 1⟩ ⟨2024, 3, 2⟩ = true := by
  decide

/-- Source: DL 48/1995 [corpo] art. 118 n.º 1 b)–d) (vigor 2024-02-14). CP prescription in years
for a prison maximum given in months (≤ 10 years): ≥ 5 y → 10; ≥ 1 y → 5; otherwise 2. -/
def cpPrescriptionYears (maxMonths : Nat) : Nat :=
  if 60 ≤ maxMonths then 10 else if 12 ≤ maxMonths then 5 else 2

/-! ## Crimes (arts. 135–156) -/

/-- Source: LO 1/2006 [decreto] art. 135 (vigor 1900-01-01). Persons of art. 60.º breaching
neutrality / impartiality (regime applicable from the decree marking the election, art. 60.º n.º 4):
prison up to 1 year and fine 500–2 000 €. -/
def art135 (coveredByArt60 afterDecree breach : Bool) : Option Pen :=
  if coveredByArt60 && afterDecree && breach then some ⟨1, 12, 500, 2000⟩ else none

/-- Source: LO 1/2006 [decreto] art. 136 (vigor 1900-01-01). Use of a party's name / acronym /
symbol during the campaign intending to harm or insult it: prison up to 1 year, fine 100–500 €. -/
def art136 (duringCampaign usesSign intentToHarm : Bool) : Option Pen :=
  if duringCampaign && usesSign && intentToHarm then some ⟨1, 12, 100, 500⟩ else none

/-- Source: LO 1/2006 [decreto] art. 137 (vigor 1900-01-01). Breach of art. 76.º (political
propaganda through commercial advertising, from the decree marking the election): fine only,
1 000–10 000 €. -/
def art137 (afterDecree commercialAdPropaganda : Bool) : Option Pen :=
  if afterDecree && commercialAdPropaganda then some ⟨0, 0, 1000, 10000⟩ else none

inductive Station | radio | tv
  deriving DecidableEq, Repr

/-- Source: LO 1/2006 [decreto] art. 138 n.ºs 1–2 (vigor 1900-01-01). Each breach of arts. 65.º /
66.º is a contra-ordenação: radio 37 500–125 000 €, TV 125 000–250 000 €; applied by the CNE. -/
def coima138 : Station → Nat × Nat
  | .radio => (37500, 125000)
  | .tv => (125000, 250000)

/-- Coima for `n` breaches (one coima per infraction): total bounds. -/
def coima138Total (s : Station) (n : Nat) : Nat × Nat := (n * (coima138 s).1, n * (coima138 s).2)

/-- Source: LO 1/2006 [decreto] art. 139 n.ºs 1–2 (vigor 1900-01-01). Suspension of the airtime of a
candidacy on ground a) (defamation, insult, offence to democratic institutions, call to disorder /
insurrection, incitement to hatred / violence / war) or b) (commercial advertising); graded between
1 day and the remaining campaign days; covers all stations. -/
def suspensionOk (groundA groundB : Bool) (days remaining : Nat) : Bool :=
  (groundA || groundB) && decide (1 ≤ days ∧ days ≤ remaining)

/-- Source: LO 1/2006 [decreto] art. 140 n.ºs 1, 2, 4 (vigor 1900-01-01). Requested by the Ministério
Público (own initiative or at the request of the CNE or another party/coalition); the candidacy is
notified "imediatamente" (`g` hours) and has 24 h to contest; TC decides "no prazo de um dia".
Returns the latest decision hour, or `none` if no valid requester. -/
def suspensionDecision (byMP : Bool) (request g : Nat) : Option Nat :=
  if byMP then some (request + g + 24 + 24) else none

/-- If the decision comes with fewer than one full campaign day left, no suspension is gradable. -/
theorem suspension_needs_time (a b : Bool) (days : Nat) :
    suspensionOk a b days 0 = false := by
  unfold suspensionOk; cases a <;> cases b <;> simp <;> omega

/-- The art. 140 chain alone uses 48 h + `g`: a request made when the remaining campaign is at most
48 h + `g` leaves no campaign time after the latest lawful decision. -/
theorem suspension_late_request (request g campaignEnd : Nat) (h : campaignEnd ≤ request + g + 48) :
    ∀ d, suspensionDecision true request g = some d → campaignEnd ≤ d := by
  intro d hd; unfold suspensionDecision at hd; simp at hd; omega

/-- Source: LO 1/2006 [decreto] art. 141 (vigor 1900-01-01). Preventing a meeting / rally / procession
of electoral propaganda: prison 6 months – 1 year and fine 100–1 000 €. -/
def art141 (prevents : Bool) : Option Pen := if prevents then some ⟨6, 12, 100, 1000⟩ else none

/-- Source: LO 1/2006 [decreto] art. 142 (vigor 1900-01-01). Promoting meetings etc. against art. 62.º:
prison up to 6 months. -/
def art142 (promotesAgainstArt62 : Bool) : Option Pen :=
  if promotesAgainstArt62 then some ⟨1, 6, 0, 0⟩ else none

/-- Source: LO 1/2006 [decreto] art. 143 (vigor 1900-01-01). Owner / operator of a theatre failing the
duties of art. 68.º n.º 2 and art. 73.º: prison up to 6 months and fine 1 000–5 000 €. -/
def art143 (ownerOrOperator breachesDuty : Bool) : Option Pen :=
  if ownerOrOperator && breachesDuty then some ⟨1, 6, 1000, 5000⟩ else none

/-- Source: LO 1/2006 [decreto] art. 145 n.ºs 1–2 (vigor 1900-01-01). Damaging / hiding posted
propaganda: prison up to 6 months and fine 100–1 000 €; not punished if posted on the agent's own
house or establishment without consent, or if "francamente desactualizada". -/
def art145 (damages postedOnOwnPremisesNoConsent franklyOutdated : Bool) : Option Pen :=
  if damages && !postedOnOwnPremisesNoConsent && !franklyOutdated then some ⟨1, 6, 100, 1000⟩
  else none

/-- Source: LO 1/2006 [decreto] art. 146 (vigor 1900-01-01). Postal employee diverting / withholding /
not delivering propaganda: prison up to 2 years and fine 50–500 €. -/
def art146 (postalEmployee diverts : Bool) : Option Pen :=
  if postalEmployee && diverts then some ⟨1, 24, 50, 500⟩ else none

/-- Days relative to the election day (0 = election day, 1 = the day before). -/
structure PropagandaAct where
  daysBefore : Nat
  metresFromPolls : Option Nat   -- `none`: not at / near a polling station

/-- Source: LO 1/2006 [decreto] art. 147 n.ºs 1–2 (vigor 1900-01-01). Propaganda on election day or the
day before: prison up to 6 months, fine 50–500 €; on election day at the polling stations or within
500 m: prison up to 6 months, fine 100–1 000 € (n.º 2 applied as the special provision). -/
def art147 (a : PropagandaAct) : Option Pen :=
  match a.daysBefore, a.metresFromPolls with
  | 0, some m => if m ≤ 500 then some ⟨1, 6, 100, 1000⟩ else some ⟨1, 6, 50, 500⟩
  | 0, none => some ⟨1, 6, 50, 500⟩
  | 1, _ => some ⟨1, 6, 50, 500⟩
  | _, _ => none

/-- Source: LO 1/2006 [decreto] art. 147 n.º 1 (vigor 1900-01-01). The n.º 1 frame alone. -/
def art147n1 (daysBefore : Nat) : Option Pen :=
  if daysBefore ≤ 1 then some ⟨1, 6, 50, 500⟩ else none

/-- Every n.º 2 case is also an n.º 1 case, and the frame applied is never milder. -/
theorem art147_special_dominates (a : PropagandaAct) (p : Pen) (h : art147 a = some p) :
    ∃ q, art147n1 a.daysBefore = some q ∧ q.lo ≤ p.lo ∧ q.hi ≤ p.hi ∧ q.fLo ≤ p.fLo ∧ q.fHi ≤ p.fHi := by
  rcases a with ⟨d, m⟩
  unfold art147 at h; unfold art147n1
  match d, m with
  | 0, some m =>
    simp at h; split at h <;> simp at h <;> subst h <;> exact ⟨_, rfl, by decide⟩
  | 0, none => simp at h; subst h; exact ⟨_, rfl, by decide⟩
  | 1, _ => simp at h; subst h; exact ⟨_, rfl, by decide⟩
  | n + 2, some _ => simp at h
  | n + 2, none => simp at h

/-- Source: LO 1/2006 [decreto] art. 148 n.ºs 1–2 (vigor 1900-01-01). Voting without electoral
capacity: fine 50–500 €; fraudulently, assuming the identity of a registered citizen: prison
6 months – 2 years. -/
def art148 (noCapacity presentsToVote fraudIdentity : Bool) : Option Pen :=
  if noCapacity && presentsToVote then
    if fraudIdentity then some ⟨6, 24, 0, 0⟩ else some ⟨0, 0, 50, 500⟩
  else none

/-- Source: LO 1/2006 [decreto] art. 149 (vigor 1900-01-01). Contributing to the admission of a
non-entitled voter or the exclusion of an entitled one, or a doctor falsely certifying incapacity:
prison up to 2 years and fine 100–1 000 €. -/
def art149 (admitsNonEntitled excludesEntitled doctorFalseCertificate : Bool) : Option Pen :=
  if admitsNonEntitled || excludesEntitled || doctorFalseCertificate then some ⟨1, 24, 100, 1000⟩
  else none

/-- Source: LO 1/2006 [decreto] art. 150 (vigor 1900-01-01). An authority that, with dolo, on election
day makes an elector leave or stay away from home so he cannot vote: prison up to 2 years, fine
500–2 000 €. -/
def art150 (authority dolo electionDay keepsAway : Bool) : Option Pen :=
  if authority && dolo && electionDay && keepsAway then some ⟨1, 24, 500, 2000⟩ else none

/-- Source: LO 1/2006 [decreto] art. 151 (vigor 1900-01-01). Companion of a blind / disabled voter who,
with dolo, expresses his will unfaithfully: prison 6 months – 2 years, fine 500–2 000 €. -/
def art151 (companion dolo unfaithful : Bool) : Option Pen :=
  if companion && dolo && unfaithful then some ⟨6, 24, 500, 2000⟩ else none

/-- Source: LO 1/2006 [decreto] art. 152 (vigor 1900-01-01). Revealing, in the polling station or
within 500 m, the list one will vote / voted for: coima 10–100 €. -/
def coima152 (reveals : Bool) (metresFromPolls : Nat) : Option (Nat × Nat) :=
  if reveals && decide (metresFromPolls ≤ 500) then some (10, 100) else none

/-- Source: LO 1/2006 [decreto] art. 153 (vigor 1900-01-01). Holder of public power, public official /
agent, or minister of a cult abusing or using functions to coerce / induce / influence voting:
prison 6 months – 2 years, fine 1 000–10 000 €. -/
def art153 (qualifiedSubject usesFunctions influences : Bool) : Option Pen :=
  if qualifiedSubject && usesFunctions && influences then some ⟨6, 24, 1000, 10000⟩ else none

/-- Outcome of art. 154: frame, plus nullity of the sanction and readmission if dismissal happened. -/
structure Outcome154 where
  pen : Pen
  sanctionNull : Bool
  readmission : Bool

/-- Source: LO 1/2006 [decreto] art. 154 (vigor 1900-01-01). Dismissal / threat / other sanction for
voting or not, or for campaign participation: prison up to 2 years, fine 500–2 000 €, the sanction
null and automatic readmission "se o despedimento tiver chegado a efectuar-se". -/
def art154 (sanctionsOrThreatens electoralMotive dismissed : Bool) : Option Outcome154 :=
  if sanctionsOrThreatens && electoralMotive then
    some ⟨⟨1, 24, 500, 2000⟩, true, dismissed⟩
  else none

/-- Source: LO 1/2006 [decreto] art. 155 n.ºs 1–2 (vigor 1900-01-01). Presiding officer not showing the
ballot box before voting: fine 100–1 000 €; if ballots were inside, also prison up to 6 months
(without prejudice to art. 156). -/
def art155 (president notShown ballotsInside : Bool) : Option Pen :=
  if president && notShown then
    if ballotsInside then some ⟨1, 6, 100, 1000⟩ else some ⟨0, 0, 100, 1000⟩
  else none

/-- Source: LO 1/2006 [decreto] art. 156 (vigor 1900-01-01). Fraudulent ballot stuffing, seizing the
box with uncounted ballots, or seizing ballots from the opening to the apuramento geral: prison
6 months – 2 years, fine 2 000–20 000 €. -/
def art156 (fraud stuffs seizesBox seizesBallots inPeriod : Bool) : Option Pen :=
  if fraud && (stuffs || ((seizesBox || seizesBallots) && inPeriod)) then some ⟨6, 24, 2000, 20000⟩
  else none

/-! ## Cross-checks -/

/-- The prison frames of this batch keyed as in `madeiraFrames` (n.º 2 variants as `art*10+2`). -/
def batchFrames : List (Nat × Option Pen) :=
  [ (135, art135 true true true), (136, art136 true true true), (141, art141 true),
    (142, art142 true), (143, art143 true true), (145, art145 true false false),
    (146, art146 true true), (147, art147 ⟨1, none⟩), (1472, art147 ⟨0, some 0⟩),
    (1482, art148 true true true), (149, art149 true false false), (150, art150 true true true true),
    (151, art151 true true true), (153, art153 true true true),
    (154, (art154 true true false).map Outcome154.pen), (1552, art155 true true true),
    (156, art156 true true false false false) ]

/-- Full agreement, except that `madeiraFrames` records for 155 n.º 2 only the added prison, while
`art155` returns the cumulative n.º 1 fine + n.º 2 prison; prison bounds agree everywhere. -/
theorem frames_match_PresidenteRegioes :
    (batchFrames.filter (fun x => x.1 ≠ 1552)).all
      (fun x => decide (x.2 = madeiraFrames.lookup x.1)) = true ∧
    batchFrames.all (fun x => decide (x.2.map (fun p => (p.lo, p.hi)) =
      (madeiraFrames.lookup x.1).map (fun p => (p.lo, p.hi)))) = true := by decide +kernel

/-- Every frame of the batch has a prison maximum ≤ 2 years, so CP art. 118 would give 2 or 5 years,
always more than the 1 year of art. 132. -/
theorem electoral_prescription_shorter :
    batchFrames.all (fun x => match x.2 with
      | some p => decide (p.hi ≤ 24 ∧ 1 < cpPrescriptionYears p.hi)
      | none => false) = true := by decide +kernel

end Law.Acts.LO_1_2006.P027
