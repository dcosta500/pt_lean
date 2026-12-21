import Law.Common

/-!
# Decreto Legislativo Regional n.º 29/2010/A (regime jurídico da pesca e da marinha regional de pesca, Açores) — batch 020

## Articles formalized (context `decreto`)
114 (rol de tripulação), 115 (deadlines for copies of the rol), 118 (rol
colectivo), 131 (5-year caducity of the authentication), 135 (120-day decision deadline, silence), 136 (provisional
exercise ≤ 1 year), 143 and 148 (radio certificates: validity and revalidation), 153–156 (engine-power certificates),
183-A (who is liable), 184 (destination of coima revenue), 185-A (four coima frames, legal persons, open-deck halving,
crime prevails), 186 (labour contra-ordenações: classes, who is punished), 187 (crew/rol coima frames), 188 (measure,
reincidence, benefit-based maxima), 190-A n.º 2 (duration of accessory sanctions), 190-F (points on the licence),
190-H (points of the captain and suspensions), 192-C n.º 1 (5 business days), 192-D (adjournment once, notice
windows), 195 (precautionary measures: competence, 72 h, deduction, illegal catch).
Triaged: none (`results/triage/DLR_29_2010_A_020.jsonl` is empty).

## Modelling choices and readings
* Money in cents (`Nat`). Business days are counted by the caller (`Nat` inputs); calendar days use `Date.addDays`;
  "N anos a contar de X" is `addYears X N` (same day N years later, clipped to month end) and the last day counts.
* Art. 185-A n.ºs 5 and 6: both speak of the limits "fixados nos n.os 1 a 4". Reading A (`frame185A`) halves the
  legal-person maximum of n.º 5 as well; reading B (`frame185A_B`) halves only the n.º 1–4 limits and leaves the n.º 5
  maximum untouched. `art185A_readings_differ`: for legal persons on open-deck vessels the maxima differ (e.g.
  125 000 € vs 250 000 € in n.º 1). Noted, not a finding (no rule is lost under either reading).
* Art. 188 n.º 5/6: "coima correspondente, no máximo, ao quíntuplo do benefício ... tendo como limite o triplo da
  moldura máxima". Two readings: literal cap (`max188Literal` = min(5·b, 3·M) replaces the frame maximum) and
  elevation (`max188Elev` = max(M, min(5·b, 3·M))). See Findings.
* Art. 188 n.º 4: reincidence counts the earlier conviction only if the new offence is committed no later than three
  years after the earlier decision became final (`reincidente`). N.º 6 "repetição ... num período de cinco anos" is a
  separate 5-year window (`repeated188`); `repetition_window_wider` shows it reaches offences that are no longer
  reincidence.
* Art. 190-F n.º 2 removes 2 points only when the total exceeds 2, so n.º 3's proviso ("desde que tal benefício não
  implique a anulação da totalidade dos pontos") can never bite (`art190F_proviso_redundant`). Redundancy, a note.
* Art. 190-H n.º 2: suspension months by accumulated points (30 → 2, 70 → 4, 100 → 8, ≥130 → 12), read as thresholds
  ("a partir de" is only written in d), but a)–c) are read as "from N points").
* Art. 187 n.º 5 raises the legal-person maxima of n.ºs 1–3 only; for n.º 4 (no rol on board) the legal-person maximum
  stays 2 500 €, equal to the doubled n.º 3 maximum (`art187_n4_legal_eq_n3`). Art. 114 n.º 7 makes an expired rol or a
  missing crew entry equal to "falta de rol", so it falls under art. 187 n.º 4 (`expired_rol_fined_as_missing`).
  A missing rol may also be read as "não dispor a bordo de ... documentos legalmente obrigatórios" (art. 185-A n.º 3
  p), 250–25 000 €); the special rule of art. 187 n.º 4 is read as prevailing. Note only.
* Art. 186 n.º 5 sends the amounts to the labour regimes (not read here): only the classification and the persons
  punished are encoded. "Instruções expressas" and the 183-A n.º 2 link to the activity are `Bool` inputs.
* Art. 190-D n.ºs 1–2 (outside the batch, read from the DB) is encoded only to state which offences may be graves.

## Findings
* `art188_literal_empty`, `art188_grave_without_benefit`, `art188_elev_bounds`: depends on the
  reading. Art. 188 n.º 5 punishes grave infractions with a coima «correspondente, no máximo, ao
  quíntuplo do benefício obtido com a infração em causa, tendo como limite o triplo da moldura
  máxima abstratamente possível».
  - Read as an upper bound that replaces the frame maximum, it caps the coima at five times the
    benefit. Art. 190-D n.º 2 a), b), d) allow qualifying an offence as grave with no economic
    benefit at all (area classificada, repetition, fraud); then the cap is 0 € (or any amount below
    the frame minimum, e.g. 750 € in art. 185-A n.º 1) and the frame is empty: the aggravated
    offence could not be fined.
  - Read as only raising the maximum when there is an economic benefit, it does not lower the frame:
    the maximum stays between M and 3·M (`art188_elev_bounds`). No defect.

## Left out
Art. 114 n.ºs 1, 2, 4 (definitions/content, encoded only as `Bool` inputs); art. 115 n.ºs 5–6 and 118 n.º 1 model
(portarias, protocols); art. 143/148 n.º 5 and 153 n.º 4 (exam dispensation, reference to art. 142 n.º 3);
art. 188 n.º 1 (judgment criteria); art. 190-A n.º 1 list and n.º 3; art. 190-H n.º 7; art. 192-C n.ºs 2–5;
art. 195 n.ºs 1, 3 lists, 6–7 — descriptive or organisational.
-/

namespace Law.Acts.DLR_29_2010_A.P020

open Law

/-! ## Calendar helper -/

/-- Same month and day `n` years later; if that day does not exist, the last day of that month. -/
def addYears (t : Date) (n : Nat) : Date :=
  ⟨t.y + n, t.m, min t.d (Date.daysInMonth (t.y + n) t.m)⟩

/-! ## Art. 114 — rol de tripulação -/

/-- State of the rol on board for one trip. -/
structure RolOnBoard where
  present : Bool
  /-- Last day of validity written in the rol, if any (`none`: valid for the trip(s)). -/
  validUntil : Option Date
  /-- Every crew member on board is registered for this trip. -/
  allAboardRegistered : Bool

/-- Source: DLR 29/2010/A [decreto] art. 114 n.º 5 (vigor 2012-07-07). A term written in the rol is admissible only if
it does not exceed two years from issue. -/
def termAdmissible (issue term : Date) : Prop := term ≤ addYears issue 2

instance (i t : Date) : Decidable (termAdmissible i t) := inferInstanceAs (Decidable (t ≤ _))

/-- Source: DLR 29/2010/A [decreto] art. 114 n.º 3, 6, 7 (vigor 2012-07-07). Use of the vessel on `day` counts as
"falta de rol de tripulação a bordo" unless a case of the diploma exempts it: no rol, an expired rol, or a crew
member on board not registered. -/
def faltaDeRol (r : RolOnBoard) (day : Date) (exempt : Bool) : Bool :=
  !exempt && (!r.present ||
    (match r.validUntil with | some t => decide (t < day) | none => false) ||
    !r.allAboardRegistered)

/-! ## Art. 115 — copies of the rol -/

/-- Source: DLR 29/2010/A [decreto] art. 115 n.º 1 (vigor 1900-01-01). Who may draw up and sign the rol. -/
inductive Signer | armador | mestreEmRepresentacao | other

def validSigner : Signer → Bool
  | .armador => true
  | .mestreEmRepresentacao => true
  | .other => false

/-- Receiving entities of art. 115 n.º 2. -/
inductive Receiver | autoridadeMaritima | lotacor | riac | associacao

/-- Source: DLR 29/2010/A [decreto] art. 115 n.º 3 (vigor 1900-01-01). LOTAÇOR, RIAC or the association must forward
the copy to the maritime authority of the port of registry within one business day (`bd` = business days elapsed);
the maritime authority itself has no such duty. -/
def forwardOnTime115 : Receiver → Nat → Bool
  | .autoridadeMaritima, _ => true
  | _, bd => decide (bd ≤ 1)

/-- Source: DLR 29/2010/A [decreto] art. 115 n.º 4 (vigor 1900-01-01). Monthly remittance to the fisheries department
is due on the first business day of each month (`ordinal` = business-day ordinal of the remittance in that month). -/
def monthlyOnTime (ordinal : Nat) : Bool := decide (ordinal ≤ 1)

/-! ## Art. 118 — rol colectivo -/

/-- Source: DLR 29/2010/A [decreto] art. 118 n.º 1, 5 (vigor 1900-01-01). A collective rol may be issued only for two or
more vessels of the same owner, and its crew may not be smaller than the sum of the minimum safe crews. -/
def collectiveRolOk (sameOwner : Bool) (minCrews : List Nat) (crewListed : Nat) : Bool :=
  sameOwner && decide (2 ≤ minCrews.length) && decide (minCrews.foldr (· + ·) 0 ≤ crewListed)

/-- Source: DLR 29/2010/A [decreto] art. 118 n.º 6 (vigor 1900-01-01). Each vessel under way must carry at least its
minimum safe crew (in number; qualification is a `Bool`). -/
def collectiveVesselOk (underWay : Bool) (minCrew aboard : Nat) (qualified : Bool) : Bool :=
  !underWay || (decide (minCrew ≤ aboard) && qualified)

/-! ## Arts. 131, 135, 136 — recognition of certificates -/

/-- Source: DLR 29/2010/A [decreto] art. 131 n.º 2 (vigor 1900-01-01). The authentication document is effective on `d`
only within the recognised certificate's terms and never after five years from its issue. -/
def authenticationEffective (issue d : Date) (withinCertificateTerms : Bool) : Bool :=
  withinCertificateTerms && decide (issue ≤ d) && decide (d ≤ addYears issue 5)

/-- Source: DLR 29/2010/A [decreto] art. 135 n.º 1 (vigor 1900-01-01). Decision deadline: 120 days from receipt. -/
def decisionDeadline (receipt : Date) : Date := receipt.addDays 120

/-- Source: DLR 29/2010/A [decreto] art. 135 n.º 2, 3 (vigor 1900-01-01). Appeal "nos termos gerais" lies against a
refusal, or once the 120 days have passed with no decision communicated. -/
def appealAvailable (receipt today : Date) (decision : Option Bool) : Bool :=
  match decision with
  | some false => true
  | some true => false
  | none => decide (decisionDeadline receipt < today)

/-- Source: DLR 29/2010/A [decreto] art. 136 n.º 1, 3 (vigor 1900-01-01). Provisional exercise of functions while
recognition is pending: authorised by the department, in special circumstances, for at most one year; the original
certificate and the declaration of pendency must be on board. -/
def provisionalOk (authorised special docsOnBoard : Bool) (start d : Date) : Bool :=
  authorised && special && docsOnBoard && decide (start ≤ d) && decide (d ≤ addYears start 1)

/-! ## Arts. 143, 148 — radiocommunication certificates -/

inductive RadioCert
  | gmdssGeral | gmdssRestrito | gmdssA1A2 | gmdssA1   -- art. 143 n.º 1 a)–d)
  | rtGeral | rtRestrito | rtClasseA | rtClasseB         -- art. 148 n.º 1 a)–d)
  deriving DecidableEq

/-- Source: DLR 29/2010/A [decreto] art. 143 n.º 2, 3 (vigor 1900-01-01). Source: DLR 29/2010/A [decreto] art. 148 n.º 2, 3
(vigor 1900-01-01). Validity in years; `none` = indefinite. -/
def radioValidity : RadioCert → Option Nat
  | .gmdssGeral | .gmdssRestrito | .rtGeral => none
  | _ => some 5

/-- Source: DLR 29/2010/A [decreto] art. 143 n.º 4 (vigor 1900-01-01). Source: DLR 29/2010/A [decreto] art. 148 n.º 4
(vigor 1900-01-01). Revalidation of a 5-year certificate needs a new exam unless the seafarer was embarked at least
12 months in total during the validity period. -/
def revalidationNeedsExam (c : RadioCert) (monthsEmbarked : Nat) : Bool :=
  (radioValidity c).isSome && decide (monthsEmbarked < 12)

/-- The restricted GMDSS certificate is indefinite but the restricted radiotelephony one expires: the two
"restrito" certificates are treated differently. -/
theorem restricted_differ : radioValidity .gmdssRestrito = none ∧ radioValidity .rtRestrito = some 5 := ⟨rfl, rfl⟩

/-! ## Arts. 153–156 — engine certificates -/

inductive EngineCert | kw150 | kw250 | kw350 | sobrevivencia

/-- Source: DLR 29/2010/A [decreto] art. 153 n.º 2 (vigor 1900-01-01). All "certificados diversos" are valid
indefinitely (`none`). -/
def engineValidity (_ : EngineCert) : Option Nat := none

/-- Source: DLR 29/2010/A [decreto] art. 153 n.º 3 (vigor 1900-01-01). Issued on exam approval or exam dispensation. -/
def engineIssuable (approved dispensed : Bool) : Bool := approved || dispensed

/-- Power ceiling in kW of each engine certificate (none for the safety certificate). -/
def engineCeiling : EngineCert → Option Nat
  | .kw150 => some 150   -- art. 154
  | .kw250 => some 250   -- art. 155
  | .kw350 => some 350   -- art. 156
  | .sobrevivencia => none

/-- Source: DLR 29/2010/A [decreto] art. 154 (vigor 1900-01-01). Source: DLR 29/2010/A [decreto] art. 155
(vigor 1900-01-01). Source: DLR 29/2010/A [decreto] art. 156 (vigor 1900-01-01). The certificate allows functions of
maquinista prático de 3.ª classe on regional vessels with internal-combustion propulsion of power ≤ its ceiling. -/
def mayActAsMaquinista3 (c : EngineCert) (internalCombustion : Bool) (kw : Nat) : Bool :=
  match engineCeiling c with
  | some cap => internalCombustion && decide (kw ≤ cap)
  | none => false

/-- A higher certificate covers every engine a lower one covers. -/
theorem engine_certs_nested (ic : Bool) (kw : Nat) :
    (mayActAsMaquinista3 .kw150 ic kw → mayActAsMaquinista3 .kw250 ic kw) ∧
    (mayActAsMaquinista3 .kw250 ic kw → mayActAsMaquinista3 .kw350 ic kw) := by
  cases ic <;> simp [mayActAsMaquinista3, engineCeiling] <;> omega

/-! ## Art. 183-A — liability -/

/-- Source: DLR 29/2010/A [decreto] art. 183-A n.º 2 (vigor 2020-04-14). A collective entity (even irregular or
without legal personality) is liable when the facts were or should have been committed in its activity, in its name
or on its behalf, by its organ holders, agents, representatives or workers. -/
def collectiveLiable (inActivityOrNameOrBehalf byOrganAgentRepOrWorker : Bool) : Bool :=
  inActivityOrNameOrBehalf && byOrganAgentRepOrWorker

/-- Source: DLR 29/2010/A [decreto] art. 183-A n.º 3, 4 (vigor 2020-04-14). Organ holders, partners or associates are
jointly liable for the coima of a liable collective entity; the captain or master is always also liable. -/
def jointlyLiableForCoima (collectiveIsLiable isOrganHolderPartnerOrAssociate : Bool) : Bool :=
  collectiveIsLiable && isOrganHolderPartnerOrAssociate

/-! ## Art. 184 — destination of coima revenue (milli-percent) -/

inductive Destination | autuante | instrutora | fundo | regiao

/-- Source: DLR 29/2010/A [decreto] art. 184 n.º 1, 2 (vigor 1900-01-01). Share of the coima for the entity that drew up
the auto (20 %), for the instructing entity (20 %), and for the Fundo de Compensação Salarial (60 %); a share of a
regional service goes to the Região instead. Returns (destination, rate) pairs. -/
def revenueSplit (autuanteRegional instrutoraRegional : Bool) : List (Destination × Rate) :=
  [ (if autuanteRegional then .regiao else .autuante, 20000),
    (if instrutoraRegional then .regiao else .instrutora, 20000),
    (.fundo, 60000) ]

theorem revenueSplit_total (a b : Bool) : ((revenueSplit a b).map Prod.snd).foldr (· + ·) 0 = 100000 := by
  cases a <;> cases b <;> decide

/-! ## Art. 185-A — coima frames -/

inductive Tier | t1 | t2 | t3 | t4
  deriving DecidableEq

structure Frame where
  lo : Nat
  hi : Nat
  deriving DecidableEq, Repr

/-- Source: DLR 29/2010/A [decreto] art. 185-A n.º 1, 2, 3, 4, 5 (vigor 2020-04-14). Frames in cents for natural persons
(n.ºs 1–4) and the raised legal-person maxima (n.º 5). -/
def base185A (t : Tier) (legal : Bool) : Frame :=
  match t with
  | .t1 => ⟨75000, if legal then 25000000 else 5000000⟩
  | .t2 => ⟨60000, if legal then 12500000 else 3750000⟩
  | .t3 => ⟨25000, if legal then 7500000 else 2500000⟩
  | .t4 => ⟨15000, if legal then 2500000 else 500000⟩

/-- Source: DLR 29/2010/A [decreto] art. 185-A n.º 6 (vigor 2020-04-14). Reading A: on open-deck vessels or without the
help of vessels, the minimum and the (possibly raised) maximum are halved. -/
def frame185A (t : Tier) (legal openDeck : Bool) : Frame :=
  let f := base185A t legal
  if openDeck then ⟨f.lo / 2, f.hi / 2⟩ else f

/-- Source: DLR 29/2010/A [decreto] art. 185-A n.º 6 (vigor 2020-04-14). Reading B: only the limits "fixados nos n.os 1 a
4" are halved; the legal-person maximum of n.º 5 is kept. -/
def frame185A_B (t : Tier) (legal openDeck : Bool) : Frame :=
  if openDeck then
    ⟨(base185A t false).lo / 2, if legal then (base185A t true).hi else (base185A t false).hi / 2⟩
  else base185A t legal

/-- Source: DLR 29/2010/A [decreto] art. 185-A n.º 7 (vigor 2020-04-14). If the fact is also a crime, only the crime is
punished; accessory sanctions and points of the contra-ordenação still apply. Returns (coima applies, accessories
and points apply). -/
def crimePrevails (alsoCrime : Bool) : Bool × Bool := (!alsoCrime, true)

/-- Every frame is non-empty, under both readings, and halving is exact (no cent lost). -/
theorem frames185A_ok : ∀ t : Tier, ∀ l o : Bool,
    (frame185A t l o).lo ≤ (frame185A t l o).hi ∧ (frame185A_B t l o).lo ≤ (frame185A_B t l o).hi ∧
    (base185A t l).lo % 2 = 0 ∧ (base185A t l).hi % 2 = 0 := by
  intro t l o; cases t <;> cases l <;> cases o <;> decide

/-- Tiers are strictly ordered: both bounds fall from n.º 1 to n.º 4, for natural and legal persons. -/
theorem tiers_ordered (l : Bool) :
    (base185A .t2 l).lo < (base185A .t1 l).lo ∧ (base185A .t3 l).lo < (base185A .t2 l).lo ∧
    (base185A .t4 l).lo < (base185A .t3 l).lo ∧ (base185A .t2 l).hi < (base185A .t1 l).hi ∧
    (base185A .t3 l).hi < (base185A .t2 l).hi ∧ (base185A .t4 l).hi < (base185A .t3 l).hi := by
  cases l <;> decide

/-- The two readings of n.ºs 5–6 differ exactly for legal persons on open-deck vessels (maximum doubled under B). -/
theorem art185A_readings_differ (t : Tier) (l o : Bool) :
    frame185A t l o ≠ frame185A_B t l o ↔ (l = true ∧ o = true) := by
  cases t <;> cases l <;> cases o <;> decide

/-! ## Art. 186 — labour contra-ordenações -/

inductive LabourClass | muitoGrave | grave | leve

inductive LabourFact
  | minorUnder16          -- n.º 1
  | notRegistered         -- n.º 2 a)
  | unauthorisedFunctions -- n.º 2 b)
  | doubleRegistration    -- n.º 3 a)
  | missingCertificates   -- n.º 3 b)

/-- Source: DLR 29/2010/A [decreto] art. 186 n.º 1, 2, 3 (vigor 1900-01-01). Class of each labour offence; n.º 1 applies
only to minors under 16 (`age` in years). -/
def labourClass : LabourFact → Option LabourClass
  | .minorUnder16 => some .muitoGrave
  | .notRegistered | .unauthorisedFunctions => some .grave
  | .doubleRegistration | .missingCertificates => some .leve

def minorOffence (age : Nat) : Bool := decide (age < 16)

/-- Source: DLR 29/2010/A [decreto] art. 186 n.º 4, 6 (vigor 1900-01-01). For n.º 2 and n.º 3 b) offences, besides the
material author, the owner and the seafarer in command are punished, unless the conduct was against their express
instructions; negligence is always punishable. -/
def armadorAndCommanderPunished (f : LabourFact) (againstExpressInstructions : Bool) : Bool :=
  !againstExpressInstructions &&
    (match f with
     | .notRegistered | .unauthorisedFunctions | .missingCertificates => true
     | _ => false)

/-! ## Art. 187 — crew complement and rol -/

inductive Case187 | n1 | n2 | n3 | n4

/-- Source: DLR 29/2010/A [decreto] art. 187 n.º 1, 2, 3, 4, 5 (vigor 1900-01-01). Frames in cents, imposed on the owner
and on the person governing the vessel; legal-person maxima tripled (n.ºs 1, 2) or doubled (n.º 3). -/
def frame187 (c : Case187) (legal : Bool) : Frame :=
  match c with
  | .n1 => ⟨25000, if legal then 3 * 375000 else 375000⟩
  | .n2 => ⟨12500, if legal then 3 * 250000 else 250000⟩
  | .n3 => ⟨12500, if legal then 2 * 125000 else 125000⟩
  | .n4 => ⟨12500, 250000⟩

/-- N.º 5 does not raise n.º 4: for legal persons the missing-rol maximum equals the doubled missing-certificate one. -/
theorem art187_n4_legal_eq_n3 : (frame187 .n4 true).hi = (frame187 .n3 true).hi ∧
    (frame187 .n4 true).hi = (frame187 .n4 false).hi := by decide

/-- An expired rol on board (art. 114 n.º 7) is fined as a missing rol under art. 187 n.º 4. -/
theorem expired_rol_fined_as_missing (r : RolOnBoard) (day t : Date) (hp : r.present = true)
    (hv : r.validUntil = some t) (hexp : t < day) : faltaDeRol r day false = true := by
  simp [faltaDeRol, hp, hv, hexp]

/-! ## Art. 188 — measure of the coima -/

/-- Source: DLR 29/2010/A [decreto] art. 188 n.º 2, 3, 4 (vigor 2020-04-14). Reincidence: an earlier conviction under
this diploma (or the previous fisheries regime) whose decision became final on `final`, and the new offence committed
on `newOffence` no later than three years after that date. -/
def reincidente (earlierFinal : Option Date) (newOffence : Date) : Bool :=
  match earlierFinal with
  | some f => decide (f ≤ newOffence) && decide (newOffence ≤ addYears f 3)
  | none => false

/-- Source: DLR 29/2010/A [decreto] art. 188 n.º 6 (vigor 2020-04-14). Repetition of grave infractions within five years
(the start of the period is not stated; read from the earlier grave infraction). -/
def repeated188 (earlierGrave : Option Date) (newOffence : Date) : Bool :=
  match earlierGrave with
  | some e => decide (e ≤ newOffence) && decide (newOffence ≤ addYears e 5)
  | none => false

/-- Source: DLR 29/2010/A [decreto] art. 188 n.º 5, 6 (vigor 2020-04-14). Literal reading: the maximum for a grave
infraction is k·benefit (k = 5, or 8 on repetition), limited to three times the abstract maximum `M`. -/
def max188Literal (repeated : Bool) (benefit M : Nat) : Nat :=
  min ((if repeated then 8 else 5) * benefit) (3 * M)

/-- Source: DLR 29/2010/A [decreto] art. 188 n.º 5, 6 (vigor 2020-04-14). Elevation reading: the benefit-based amount
can only raise the ordinary maximum `M`, never lower it. -/
def max188Elev (repeated : Bool) (benefit M : Nat) : Nat :=
  max M (max188Literal repeated benefit M)

/-- Source: DLR 29/2010/A [decreto] art. 190-D n.º 1, 2 (vigor 2020-04-14). Only n.º 1 and n.º 2 a)–g) offences of
art. 185-A may be qualified as graves, on at least one criterion: classified area/significant damage, repetition,
benefit above half the abstract maximum, or fraud/concealment. -/
def mayBeGrave (tier1OrTier2ag : Bool) (areaOrDamage repetition fraud : Bool) (benefit M : Nat) : Bool :=
  tier1OrTier2ag && (areaOrDamage || repetition || decide (M < 2 * benefit) || fraud)

/-- Literal reading: the frame [m, cap] is empty exactly when k·benefit falls below the minimum. -/
theorem art188_literal_empty (r : Bool) (b m M : Nat) (hm : m ≤ 3 * M) :
    max188Literal r b M < m ↔ (if r then 8 else 5) * b < m := by
  unfold max188Literal; cases r <;> simp <;> omega

/-- Finding that depends on the reading: if art. 188 n.º 5 replaces the frame maximum, an art. 185-A
n.º 1 offence qualified grave for being committed in a classified area (no benefit) has a maximum of
0 €, below the 750 € minimum. If n.º 5 only raises the maximum, there is no defect
(`art188_elev_bounds`). -/
theorem art188_grave_without_benefit :
    mayBeGrave true true false false 0 (base185A .t1 false).hi = true ∧
    max188Literal false 0 (base185A .t1 false).hi = 0 ∧
    max188Literal false 0 (base185A .t1 false).hi < (base185A .t1 false).lo := by decide

/-- Under the elevation reading the maximum is always between M and 3·M, and repetition never lowers it. -/
theorem art188_elev_bounds (r : Bool) (b M : Nat) :
    M ≤ max188Elev r b M ∧ max188Elev r b M ≤ 3 * M ∧ max188Elev false b M ≤ max188Elev true b M := by
  unfold max188Elev max188Literal; cases r <;> simp <;> omega

/-- The five-year repetition window of n.º 6 reaches offences that are no longer reincidence (n.º 4). -/
theorem repetition_window_wider :
    reincidente (some ⟨2020, 1, 10⟩) ⟨2024, 1, 10⟩ = false ∧
    repeated188 (some ⟨2020, 1, 10⟩) ⟨2024, 1, 10⟩ = true := by decide

/-! ## Art. 190-A — accessory sanctions -/

/-- Source: DLR 29/2010/A [decreto] art. 190-A n.º 2 (vigor 2020-04-14). Sanctions d)–l) last at least 30 days and at
most three years from the final decision (`endDay` is the last day of the sanction). -/
def accessoryDurationOk (finalDecision endDay : Date) : Bool :=
  decide (finalDecision.addDays 30 ≤ endDay) && decide (endDay ≤ addYears finalDecision 3)

/-! ## Art. 190-F — points on the licence -/

/-- Source: DLR 29/2010/A [decreto] art. 190-F n.º 1 (vigor 2020-04-14). Points for several grave infractions detected in
one inspection are summed up to 12. -/
def pointsOneInspection (pts : List Nat) : Nat := min (pts.foldr (· + ·) 0) 12

/-- Source: DLR 29/2010/A [decreto] art. 190-F n.º 2, 3 (vigor 2020-04-14). Removal of 2 points when the total exceeds 2,
one of the conditions a)–d) holds, the benefit was not used in the last three years, and the removal does not cancel
all points. -/
def afterRemoval (total : Nat) (condition usedInLast3Years : Bool) : Nat :=
  if 2 < total && condition && !usedInLast3Years && decide (total - 2 ≠ 0) then total - 2 else total

/-- The proviso "não implique a anulação da totalidade dos pontos" (n.º 3) adds nothing to "quando superior a 2". -/
theorem art190F_proviso_redundant (total : Nat) (h : 2 < total) : total - 2 ≠ 0 := by omega

/-- Source: DLR 29/2010/A [decreto] art. 190-F n.º 5 (vigor 2020-04-14). All points lapse if no other grave infraction is
committed within three years of the last one. -/
def licencePointsLapsed (lastGrave d : Date) (anotherGrave : Bool) : Bool :=
  !anotherGrave && decide (addYears lastGrave 3 < d)

/-! ## Art. 190-H — points of the captain -/

/-- Source: DLR 29/2010/A [decreto] art. 190-H n.º 2 (vigor 2020-04-14). Months of suspension by accumulated points. -/
def suspensionMonths (pts : Nat) : Nat :=
  if 130 ≤ pts then 12 else if 100 ≤ pts then 8 else if 70 ≤ pts then 4 else if 30 ≤ pts then 2 else 0

theorem suspension_mono (p q : Nat) (h : p ≤ q) : suspensionMonths p ≤ suspensionMonths q := by
  unfold suspensionMonths; repeat (first | split | omega)

/-- Source: DLR 29/2010/A [decreto] art. 190-H n.º 3, 4, 5 (vigor 2020-04-14). Points after a suspension: they keep
accumulating after a suspension under a)–c); after a d) suspension with training completed, and after three years
without a grave infraction, all points are cancelled. -/
def captainPointsAfter (pts : Nat) (servedTwelveMonthsWithTraining threeYearsClean : Bool) : Nat :=
  if threeYearsClean || (decide (130 ≤ pts) && servedTwelveMonthsWithTraining) then 0 else pts

/-- Source: DLR 29/2010/A [decreto] art. 190-H n.º 6 (vigor 2020-04-14). On vessels up to 12 m whose captain owns the
licensed vessel, points go to the captain only (lengths in centimetres). Returns (licence gets points, captain gets
points). -/
def pointsTargets (lengthCm : Nat) (captainIsOwner : Bool) : Bool × Bool :=
  (!(decide (lengthCm ≤ 1200) && captainIsOwner), true)

/-! ## Arts. 192-C, 192-D — witnesses -/

/-- Source: DLR 29/2010/A [decreto] art. 192-C n.º 1, 2 (vigor 2020-04-14). The defence's witnesses and experts are
indicated on the date set by the instructing entity with at least five business days' notice; official experts and
agents of authority are notified by the administrative authority instead. -/
def witnessNoticeOk (officialOrAgent : Bool) (businessDaysNotice : Nat) : Bool :=
  officialOrAgent || decide (5 ≤ businessDaysNotice)

/-- Source: DLR 29/2010/A [decreto] art. 192-D n.º 2, 3, 4 (vigor 2020-04-14). An absence is justified when caused by a
fact not attributable to the absent person, communicated with evidence 5 days before if foreseeable or up to the 3rd
day after if not (`daysBefore`/`daysAfter` relative to the scheduled day). -/
def absenceJustified (notImputable foreseeable withEvidence : Bool) (daysBefore daysAfter : Option Nat) : Bool :=
  notImputable && withEvidence &&
    (if foreseeable then (match daysBefore with | some k => decide (5 ≤ k) | none => false)
     else (match daysBefore, daysAfter with
           | some _, _ => true
           | none, some k => decide (k ≤ 3)
           | none, none => false))

/-- Source: DLR 29/2010/A [decreto] art. 192-D n.º 1, 5 (vigor 2020-04-14). The hearing may be adjourned only once, and
only for a justified absence at the first scheduling (also for the defendant). -/
def mayAdjourn (priorAdjournments : Nat) (justified : Bool) : Bool :=
  decide (priorAdjournments = 0) && justified

theorem at_most_one_adjournment (j : Bool) : mayAdjourn 1 j = false := by cases j <;> rfl

/-! ## Art. 195 — precautionary measures -/

inductive Measure | artes | pescado | produtoVenda           -- n.º 1 a)–c)
  | navio | navioPorto | veiculo | suspensaoLicenca | cessacao | interdicao   -- n.º 3 a)–f)

/-- Source: DLR 29/2010/A [decreto] art. 195 n.º 4 (vigor 2020-04-14). Measures n.º 3 d)–f) only by the Inspeção
Regional das Pescas; the others, if applied by another entity, must be reported to it within 72 hours. -/
def measureLawful (m : Measure) (byIRP : Bool) (hoursToReport : Nat) : Bool :=
  match m with
  | .suspensaoLicenca | .cessacao | .interdicao => byIRP
  | _ => byIRP || decide (hoursToReport ≤ 72)

/-- Source: DLR 29/2010/A [decreto] art. 195 n.º 2 (vigor 2020-04-14). Catch is illegal for n.º 1 b) when it breaches the
diploma's rules, except crew-complement matters (chapter V) and labour matters (chapters VI to X). -/
def catchIllegal (breachedRuleChapter : Nat) : Bool :=
  !(breachedRuleChapter = 5 || (6 ≤ breachedRuleChapter && breachedRuleChapter ≤ 10))

/-- Source: DLR 29/2010/A [decreto] art. 195 n.º 5 (vigor 2020-04-14). Days still to serve of an accessory interdiction
after deducting a total cessation measure in the same proceedings. -/
def interdictionToServe (sanctionDays cessationDays : Nat) (totalCessation : Bool) : Nat :=
  if totalCessation then sanctionDays - cessationDays else sanctionDays

/-- The rol rules (art. 114, chapter VIII) fall inside the chapters VI–X carve-out: a rol breach alone does not make the
catch seizable as illegal catch. -/
theorem rol_breach_catch_not_illegal : catchIllegal 8 = false := by decide

end Law.Acts.DLR_29_2010_A.P020
