import Law.Common
import Law.Prazos.Counting

/-!
# DL 336/89 — sociedades de agricultura de grupo (SAG), APA and EFAR, batch 007

## Articles formalized ([corpo])
3 (constitutive requirements of an SAG and the partial-integration relaxations), 4 (protected expression,
120-day grace after loss of recognition), 5 (recognition: documents, 30-day appeal, 3-month caducity and
extension of the registration deadline), 10 (3-month duty to report changes, 30-day contest, 30-day appeal),
11 (restitution with default interest, 30-day payment, coima 5 000$00–500 000$00, negligence punishable),
12 (APA: SAG regime with exceptions), 12-A (EFAR: APA regime with family-company rules), 14 (transitional
admission of up to one third of non-qualified sócios).

## Modelling choices and readings
* Capital shares are natural numbers in an arbitrary unit (the act predates the euro); "10 %" is
  `10 * quota ≥ capital`, "20 %" is `5 * quota ≥ capital`. Work volume is in hundredths of UHT (1,5 UHT = 150).
* "Agricultor a título principal", "capacidade profissional bastante" and UHT are defined by DL 79-A/87
  (art. 3 n.º 4), which is not in the DB: they are Bool inputs per sócio, never decided here.
* Art. 3 n.º 2 a) (sócios may be SAG): such a sócio is exempted from the natural-person conditions of n.º 1 a)
  (singular, adult, ATP, capacidade); n.º 1 c) still applies to every sócio, as n.º 2 does not relax it.
* Art. 3 n.º 2 e) (seat in the area of any associated farm) relaxes no rule stated in n.º 1; it is a
  permission with nothing to compute and is not modelled.
* Art. 12 n.º 1 a): "só é exigível para os gerentes ... e sócios, os quais deverão ser detentores de pelo
  menos 20% do capital social" is ambiguous; reading `collective` (the ATP sócios together hold ≥ 20 %) and
  reading `each` (every ATP sócio holds ≥ 20 %) are both encoded; `apa_readings_differ`.
* Day periods: start day excluded, calendar days (`Date.addDays`); month periods end on the corresponding day
  (`Law.Prazos.addMonths`). No rollover to a business day is modelled: none is stated in the article.
  Art. 5 n.º 3 gives no trigger for the 30-day appeal; the notification date is taken as the trigger.
* Art. 4 n.º 3: the 120-day grace covers only removal from the denominação ("retirar da sua denominação, caso
  dela faça parte"); use "como aditamento" (n.º 2 second limb) gets no grace on a literal reading
  (`grace_covers_name_not_addition`). n.º 3 is read as a special rule displacing n.º 2 during the grace.
* Art. 11 n.º 1: "juros de mora calculados à taxa legal" — the legal rate is a parameter (milli-percent per
  year); simple interest on an actual/365 basis is our modelling choice, not stated in the article.
* Art. 11 n.º 5: frame kept in escudos. n.º 6 only makes negligence punishable; no reduced negligence frame is
  stated in this article and none is modelled.

## Findings
* Art. 12 n.º 1 c): «Não se aplica aos APA a modalidade de integração parcial prevista no n.º 3 do
  artigo 2.º». Only the reference to a number that does not exist is claimed: art. 2 has a single
  paragraph, with no numbers. That an APA can use the partial integration is not claimed: c) names
  that modality and excludes it, and art. 3 n.º 2 says where it is, «Na modalidade de integração
  parcial prevista no n.º 3 do artigo 1.º». `apa_partial_literal_vs_intended` only shows what the
  reference to the letter would change.

## Notes (not findings)
* `max10_implied`: for an SAG with positive capital, the ≥ 10 % minimum share (n.º 1 e)) already implies at
  most 10 sócios (n.º 1 b)); n.º 2 c) relaxes both together, so the redundancy is harmless.
* Art. 3 n.º 2 b) lets the ATP quality be verified on the associated farms, while n.º 1 c) (principal
  activity in the society) is not relaxed; whether both can hold depends on the DL 79-A/87 definition of
  "título principal", which is not in the DB, so no claim is made.
* `art5_lawful_but_caducated`: when the general registration deadline ends after the 3 months of art. 5 n.º 4,
  n.º 5 does not shorten it (read as "prorrogado" = never earlier), so a lawful registration can still come too
  late for the recognition.

## Left out
* Organisational: art. 5 n.ºs 1, 6; art. 10 n.ºs 1, 2, 6, 7; art. 11 n.ºs 3–4 (contents of the
  debt certificate, título executivo); art. 12 n.ºs 2–3 and art. 12-A n.ºs 7–8 (protected expression and
  cadastre, encoded only as the expression's name).
-/

namespace Law.Acts.DL_336_1989.P007

open Law

/-! ## Art. 3 — constitutive requirements -/

/-- A sócio, with the judgment-laden qualities of art. 3 n.º 1 as inputs. -/
structure Socio where
  isSAG : Bool                 -- the sócio is itself an SAG (n.º 2 a))
  singular : Bool              -- natural person
  adult : Bool                 -- "maior"
  atpSociety : Bool            -- agricultor a título principal, assessed on the society
  atpFarms : Bool              -- ... assessed on the associated farms (n.º 2 b))
  capProf : Bool               -- capacidade profissional bastante
  mainActivityInSociety : Bool -- n.º 1 c)
  quota : Nat                  -- share of the capital
  votes : Nat                  -- votes the statutes give the sócio
  deriving Repr, DecidableEq

def capital (l : List Socio) : Nat := (l.map Socio.quota).sum

/-- An SAG (or APA/EFAR) as needed by art. 3. -/
structure Soc where
  socios : List Socio
  workUHT100 : Nat          -- work assured by the sócios, hundredths of UHT
  partialInt : Bool            -- modality of art. 1 n.º 3 ("integração parcial")
  statutesMention : Bool    -- n.º 3: statutes state the requirements explicitly
  deriving Repr

/-- Source: DL 336/1989 [corpo] art. 3 n.º 2 b) (vigor 1993-11-23). ATP quality: on the society, or, in the
partial modality, also on the associated farms. -/
def atp (partialInt : Bool) (s : Socio) : Bool := s.atpSociety || (partialInt && s.atpFarms)

/-- Source: DL 336/1989 [corpo] art. 3 n.º 1 a), c) (vigor 1993-11-23). Per-sócio requirements (singular,
adult, ATP + capacidade if `needATP`, principal activity in the society), with the n.º 2 a)–b) relaxations
for the partial modality. -/
def socioOK (partialInt needATP : Bool) (s : Socio) : Bool :=
  let personal :=
    if partialInt && s.isSAG then true
    else s.singular && s.adult && (!needATP || (atp partialInt s && s.capProf))
  personal && s.mainActivityInSociety

/-- Source: DL 336/1989 [corpo] art. 3 n.º 1 a)–f), n.º 2 a)–d), n.º 3 (vigor 1993-11-23). The common regime:
per-sócio conditions; ≤ 10 sócios, ≥ 1,5 UHT and ≥ 10 % of capital each unless partial; one vote per sócio;
requirements stated in the statutes. `needATP` says of which sócios ATP is demanded (all, for an SAG). -/
def regimeOK (needATP : Socio → Bool) (g : Soc) : Bool :=
  g.socios.all (fun s => socioOK g.partialInt (needATP s) s)
  && (g.partialInt || decide (g.socios.length ≤ 10))
  && (g.partialInt || decide (150 ≤ g.workUHT100))
  && (g.partialInt || g.socios.all (fun s => decide (capital g.socios ≤ 10 * s.quota)))
  && g.socios.all (fun s => s.votes == 1)
  && g.statutesMention

/-- Source: DL 336/1989 [corpo] art. 3 n.ºs 1–3 (vigor 1993-11-23). Requirements for an SAG. -/
def sagOK (g : Soc) : Bool := regimeOK (fun _ => true) g

theorem len_mul_le (l : List Socio) (c : Nat) (h : ∀ s ∈ l, c ≤ 10 * s.quota) :
    l.length * c ≤ 10 * capital l := by
  induction l with
  | nil => simp [capital]
  | cons a t ih =>
    have ha := h a (by simp)
    have ht := ih (fun s hs => h s (by simp [hs]))
    simp only [capital, List.map_cons, List.sum_cons, List.length_cons] at *
    rw [Nat.succ_mul]
    omega

/-- Note: the 10 % minimum share (n.º 1 e)) already caps the sócios at 10 (n.º 1 b)) when capital > 0. -/
theorem max10_implied (l : List Socio) (hc : 0 < capital l)
    (h : ∀ s ∈ l, capital l ≤ 10 * s.quota) : l.length ≤ 10 :=
  Nat.le_of_mul_le_mul_right (len_mul_le l _ h) hc

/-! ## Art. 4 and 11 n.ºs 5–6 — protected expression and coima -/

/-- Source: DL 336/1989 [corpo] art. 4 n.º 3 (vigor 1900-01-01). Last day of the 120-day period, counted
from the loss of recognition. -/
def graceEnd (lost : Date) : Date := lost.addDays 120

/-- Source: DL 336/1989 [corpo] art. 4 n.ºs 1–3 (vigor 1900-01-01). Is the company in breach on `today`?
Recognised SAG: never (n.º 1). Never recognised: any use (n.º 2). Former SAG: the expression in the name
after the grace end, or any use as an addition (n.º 3 covers only the name). -/
def art4Breach (recognised : Bool) (lostOn : Option Date) (inName asAddition : Bool) (today : Date) : Bool :=
  if recognised then false else
  match lostOn with
  | none => inName || asAddition
  | some l => (inName && decide (graceEnd l < today)) || asAddition

theorem grace_covers_name_not_addition (l t : Date) (h : t ≤ graceEnd l) :
    art4Breach false (some l) true false t = false ∧ art4Breach false (some l) false true t = true := by
  have h' : t.key ≤ (graceEnd l).key := h
  have : ¬ graceEnd l < t := fun h2 => by
    have h2' : (graceEnd l).key < t.key := h2
    omega
  simp [art4Breach, this]

/-- Source: DL 336/1989 [corpo] art. 11 n.º 5 (vigor 1900-01-01). Coima frame for breach of art. 4 n.ºs 2–3,
in escudos. -/
def coimaMin : Nat := 5000
def coimaMax : Nat := 500000

/-- Source: DL 336/1989 [corpo] art. 11 n.ºs 5–6 (vigor 1900-01-01). A coima `x` (escudos) may be applied:
breach of art. 4 n.ºs 2–3, with dolo or negligence (n.º 6), and within the frame. -/
def coimaLawful (breach dolo negligence : Bool) (x : Nat) : Bool :=
  breach && (dolo || negligence) && decide (coimaMin ≤ x ∧ x ≤ coimaMax)

/-! ## Art. 5 — recognition procedure -/

/-- Source: DL 336/1989 [corpo] art. 5 n.º 2 a)–c) (vigor 1900-01-01). The application is complete: pacto
social, plan identifying the art. 2 objectives, and proof of ATP/capacidade of the sócios holding it. -/
def applicationComplete (pacto plano proofATP : Bool) : Bool := pacto && plano && proofATP

/-- Source: DL 336/1989 [corpo] art. 5 n.º 3 (vigor 1900-01-01). Last day for the necessary hierarchical
appeal to the Minister: 30 days (trigger taken as the notification of the decision). -/
def art5AppealEnd (notified : Date) : Date := notified.addDays 30

/-- Source: DL 336/1989 [corpo] art. 5 n.º 4 (vigor 1900-01-01). Recognition granted before registration
caducates unless the commercial registration is made within three months of the decision. -/
def art5RegEnd (decision : Date) : Date := Law.Prazos.addMonths decision 3

def art5Caducated (decision registered : Date) : Bool := decide (art5RegEnd decision < registered)

/-- Source: DL 336/1989 [corpo] art. 5 n.º 5 (vigor 1900-01-01). The legal registration deadline is extended
to the end of the three months (never shortened). -/
def art5LegalRegDeadline (general : Date) (decision : Date) : Date :=
  if general < art5RegEnd decision then art5RegEnd decision else general

/-- When the general registration deadline ends after the three months, a registration made within it
(lawful under n.º 5) can still come too late for the recognition (n.º 4). -/
theorem art5_lawful_but_caducated (general decision reg : Date)
    (hg : art5RegEnd decision < general) (hr : art5RegEnd decision < reg) (hl : reg ≤ general) :
    reg ≤ art5LegalRegDeadline general decision ∧ art5Caducated decision reg = true := by
  have hg' : (art5RegEnd decision).key < general.key := hg
  have : ¬ general < art5RegEnd decision := fun h2 => by
    have h2' : general.key < (art5RegEnd decision).key := h2
    omega
  simp [art5LegalRegDeadline, art5Caducated, this, hl, hr]

/-- When the general deadline ends no later than the three months, registering within the n.º 5
deadline always saves the recognition. -/
theorem art5_within_extension_ok (general decision reg : Date)
    (hg : general ≤ art5RegEnd decision) (hr : reg ≤ art5LegalRegDeadline general decision) :
    art5Caducated decision reg = false := by
  have hg' : general.key ≤ (art5RegEnd decision).key := hg
  unfold art5LegalRegDeadline at hr
  have hr' : reg.key ≤ (art5RegEnd decision).key := by
    split at hr
    · exact hr
    · have : reg.key ≤ general.key := hr
      omega
  have : ¬ art5RegEnd decision < reg := fun h2 => by
    have h2' : (art5RegEnd decision).key < reg.key := h2
    omega
  simp [art5Caducated, this]

/-! ## Art. 10 — supervision -/

/-- Source: DL 336/1989 [corpo] art. 10 n.º 3 (vigor 1900-01-01). Last day to report changes to the
statutes or to quota ownership: three months after the change. -/
def art10ReportEnd (change : Date) : Date := Law.Prazos.addMonths change 3

/-- Source: DL 336/1989 [corpo] art. 10 n.º 4 (vigor 1900-01-01). Last day to contest after receiving the
registered letter: 30 days from receipt. -/
def art10ContestEnd (received : Date) : Date := received.addDays 30

/-- Source: DL 336/1989 [corpo] art. 10 n.º 5 (vigor 1900-01-01). Last day of the necessary hierarchical
appeal against withdrawal of recognition: 30 days from notification. -/
def art10AppealEnd (notified : Date) : Date := notified.addDays 30

/-- Source: DL 336/1989 [corpo] art. 10 n.º 4 (vigor 1900-01-01). Withdrawal may be decided only after the
nonconformity was notified with the warning and the contest period has run (or a contest was filed). -/
def art10MayDecide (notifiedWithWarning contested : Bool) (received today : Date) : Bool :=
  notifiedWithWarning && (contested || decide (art10ContestEnd received < today))

/-! ## Art. 11 n.ºs 1–2 — restitution -/

/-- Source: DL 336/1989 [corpo] art. 11 n.º 1 (vigor 1900-01-01). Default interest at the legal rate `r`
(milli-percent per year) on `p` cents for `days` days since the acts that justified withdrawal, in units of
10⁻⁵ cent × 1/365 (simple interest: modelling choice). Owed only if withdrawal was for breach. -/
def interestScaled (forBreach : Bool) (p : Cents) (r : Rate) (days : Nat) : Int :=
  if forBreach then p * r * days else 0

theorem interest_mono (p : Cents) (r : Rate) (hp : 0 ≤ p) (hr : 0 ≤ r) (d d' : Nat) (h : d ≤ d') :
    interestScaled true p r d ≤ interestScaled true p r d' := by
  simp only [interestScaled, if_true]
  exact Int.mul_le_mul_of_nonneg_left (by omega) (Int.mul_nonneg hp hr)

/-- Source: DL 336/1989 [corpo] art. 11 n.º 2 (vigor 1900-01-01). Last day to repay/pay after notification by
the paying or harmed body: 30 days. -/
def art11PayEnd (notified : Date) : Date := notified.addDays 30

/-! ## Art. 12 — APA -/

/-- The two readings of art. 12 n.º 1 a) on the 20 % holding. -/
inductive APARead | collective | each
  deriving DecidableEq, Repr

structure APA where
  g : Soc
  gerentesOK : Bool   -- every gerente is a natural person, ATP with capacidade
  deriving Repr

def atpSocios (g : Soc) : List Socio := g.socios.filter (fun s => atp g.partialInt s && s.capProf)

/-- Source: DL 336/1989 [corpo] art. 12 n.º 1 a) (vigor 1900-01-01). ATP + capacidade demanded of gerentes
(natural persons) and of sócios holding ≥ 20 % of the capital, under the two readings. -/
def apaShareOK : APARead → Soc → Bool
  | .collective, g => decide (capital g.socios ≤ 5 * capital (atpSocios g))
  | .each, g => (atpSocios g).all (fun s => decide (capital g.socios ≤ 5 * s.quota))

/-- Source: DL 336/1989 [corpo] art. 12 n.º 1 a)–c) (vigor 1900-01-01). APA: SAG regime without the
individual ATP demand, gerentes and the 20 % rule instead; partial integration excluded (c)), which
is `intended = true`; `false` is the reference to the letter, to a number that does not exist, and
is not claimed as the law. Art. 8 benefits (b)) carry no condition here. -/
def apaOK (rd : APARead) (intended : Bool) (a : APA) : Bool :=
  (!intended || !a.g.partialInt) && regimeOK (fun _ => false) a.g && a.gerentesOK && apaShareOK rd a.g

/-- An APA of the partial modality whose sócios are SAG (art. 3 n.º 2 a)). -/
def sagSocio : Socio := ⟨true, false, false, false, true, true, true, 1, 1⟩
def apaPartial : APA := ⟨⟨[sagSocio, sagSocio], 0, true, true⟩, true⟩

/-- Finding (reference to a number that does not exist only): an APA of the partial modality is not
valid, and the reference of art. 12 n.º 1 c) to the letter would let it pass. That such an APA is
valid is not claimed. -/
theorem apa_partial_literal_vs_intended :
    apaOK .collective false apaPartial = true ∧ apaOK .collective true apaPartial = false := by decide

def q (atpS : Bool) (n : Nat) : Socio := ⟨false, true, true, atpS, false, true, true, n, 1⟩

/-- The readings of the 20 % rule differ: two ATP sócios with 15 % each pass `collective`, fail `each`. -/
theorem apa_readings_differ :
    let a : APA := ⟨⟨[q true 15, q true 15, q false 70], 300, false, true⟩, true⟩
    apaOK .collective true a = true ∧ apaOK .each true a = false := by decide

/-! ## Art. 12-A — EFAR -/

structure EFARSocio where
  base : Socio
  age : Nat
  familyLinked : Bool       -- n.º 2 relation (incl. effective and permanent work on the farm)
  worksInCommon : Bool      -- n.º 4 participation in the common work
  physicallyImpeded : Bool  -- n.º 5 dispensation
  deriving Repr

structure EFAR where
  socios : List EFARSocio
  workUHT100 : Nat
  statutesMention : Bool
  gerentesOK : Bool
  sociosWork : Nat          -- work by sócios and non-sócio household members (n.º 6)
  totalWork : Nat           -- total work required by the farm
  deriving Repr

def EFAR.apa (e : EFAR) : APA := ⟨⟨e.socios.map EFARSocio.base, e.workUHT100, false, e.statutesMention⟩, e.gerentesOK⟩

/-- Source: DL 336/1989 [corpo] art. 12-A n.º 4 (vigor 1990-11-04). A qualifying sócio: ≥ 18, working on the
farm, ATP with capacidade. -/
def efarQualified (s : EFARSocio) : Bool :=
  decide (18 ≤ s.age) && s.base.mainActivityInSociety && s.base.atpSociety && s.base.capProf

/-- Source: DL 336/1989 [corpo] art. 12-A n.ºs 1–6 (vigor 1990-11-04). EFAR: APA regime (n.º 1; partial
modality never available), all sócios family-linked (n.º 2; spouses alone allowed, n.º 3), at least one
qualified sócio, every other sócio works in common unless physically impeded (n.ºs 4–5), and ≥ 50 % of the
work by sócios and household (n.º 6). -/
def efarOK (rd : APARead) (e : EFAR) : Bool :=
  apaOK rd true e.apa
  && e.socios.all EFARSocio.familyLinked
  && e.socios.any efarQualified
  && e.socios.all (fun s => efarQualified s || s.worksInCommon || s.physicallyImpeded)
  && decide (e.totalWork ≤ 2 * e.sociosWork)

/-! ## Art. 14 — transitional regime -/

/-- Source: DL 336/1989 [corpo] art. 14 (vigor 1900-01-01). While the DL 79-A/87 art. 12 n.º 3 exception is
in force, up to one third of the `n` sócios may be non-qualified, if gerência is held by qualified sócios
and the non-qualified ones contribute validly and work for the society. -/
def art14OK (exceptionInForce gerentesQualified contributeAndWork : Bool) (n nonQ : Nat) : Bool :=
  exceptionInForce && gerentesQualified && (nonQ == 0 || contributeAndWork) && decide (3 * nonQ ≤ n)

/-- With the 10-sócio ceiling of art. 3 n.º 1 b), at most 3 sócios can be non-qualified; with fewer than 3
sócios, none. -/
theorem art14_bounds (e g c : Bool) (n k : Nat) (h : art14OK e g c n k = true) :
    (n ≤ 10 → k ≤ 3) ∧ (n < 3 → k = 0) := by
  simp [art14OK] at h; omega

end Law.Acts.DL_336_1989.P007
