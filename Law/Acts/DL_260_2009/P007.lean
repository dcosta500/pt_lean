import Law.Common
import Law.Trabalho.Contraordenacoes

/-!
# Decreto-Lei n.º 260/2009 (temporary-work agencies and private placement agencies), batch 007

## Articles formalized
Art. 5 (licence requirements, idoneidade, organisational structure, two years of HR experience), art. 6 (licence
procedure: 30-day report, 30-day proof after the despacho, issue only after proof), art. 7 (caução: 150 months of
RMMG plus TCG, size tiers, annual update deadlines, 15 % reinforcement, average-headcount formula, coima classes),
art. 9 (communication duties, semester consular list, coima classes), art. 10 (specific caução for work abroad,
36-month exemption, 5-day notice), art. 11 n.º 2 (full-time staff at least 1 % of temporary workers, capped at 50),
art. 12 (two-month suspension, early end, revocation, 12-month lapse), art. 14 (agency object, no subcontracting),
art. 16 (mera comunicação prévia, agency structure, coimas, instalment bar), art. 18 (optional agency caução of at
least 13 RMMG), art. 22 (interdiction grounds, 10-day communication), arts. 23-28 and 28-B (agency duties and
their coima classes), art. 28-A (non-repatriation crime frames), art. 29-A (2-10-year activity ban), art. 32
(closure order), art. 33 (90-day transitional adaptation), art. 36 (entry into force 30 days after publication).

## Modelling choices and readings
* Money in cents. Caução amounts that include the "taxa contributiva global" (a parameter, milli-percent) are kept
  exact in units of 10⁻⁵ cent (`months · rmmg · (100000 + tcg)`), so no rounding is assumed.
* Agency coima frames «coima de 2800 a 6000 ou 12 000, consoante se trate de pessoa singular ou pessoa coletiva»
  are read with a shared minimum (2800) and the maximum depending on the subject. Same for grave and leve.
* Art. 7 n.º 13 defines the average headcount as the sum of the 12 monthly counts divided by 12; we carry the sum
  `S` so the average is `S/12` exactly. Art. 11 n.º 2 "1 %" of that average is rounded up (a number of workers).
* Day periods are elapsed calendar days (`Date.addDays`); month periods use a local `addMonths` (day clamped).
  Art. 36: "30 dias após a data da sua publicação" (publication 2009-09-25, from the DB header) = 2009-10-25;
  art. 33's 90 days then end 2010-01-23. Art. 33 is spent; kept because it is a dated rule.
* Art. 7 n.º 7 «reforçada para o valor correspondente a pelo menos 15 %» is read as "not less than the tier amount
  and not less than 15 % of the wage mass" (`requiredCaucao` uses `max`); a "reinforcement" never lowers it.
* Art. 10 n.º 1 a): for contracts shorter than two months the caução is the whole pay; otherwise the larger of 10 %
  of the pay and two months' pay; repatriation travel cost always added.
* Art. 12: proof on or before the end of the two months ends the suspension (n.º 3); otherwise revocation (n.º 4).
* Judgment facts ("número suficiente", "adequadas", "experiência adequada" beyond the 2-year floor, the decreto
  regulamentar's permanent-staff quota, "concreta gravidade") are Bool inputs.

## Notes (not findings)
* DB artefacts: art. 9 n.º 1's chapeau reproduces art. 6 n.º 1 (its alíneas are communications), and art. 11 n.º 1
  reproduces art. 12 n.º 1 (so art. 11 n.º 3 «prazo previsto no n.º 1» and art. 12 n.º 1 «n.os 1 ou 2 do artigo
  anterior» have no usable referent). Art. 11 n.os 1, 3, 4 are not encoded; the suspension trigger of art. 12 is a
  Bool input.
* Art. 10 n.º 2 «ou, relativamente a empresas ... constituídas há menos tempo, desde o início da sua actividade» is
  redundant: payments can only fall after the start, so the 36-month test already covers it (`art10_young_firm_redundant`).
* Art. 22 n.º 1 allows interdiction for some grave breaches (art. 28 n.º 1, art. 26 n.º 1) but not for some muito
  graves (art. 27, art. 23 n.º 1 b) and g), art. 16 n.º 7, art. 28-B) (`art22_mg_without_interdiction`): a policy
  choice. Art. 23 n.º 1 h) and n.º 3 (marítimos) carry no coima.
* Grave frame for a pessoa colectiva (max 4000) overlaps the muito grave minimum (2800) (`grave_colectiva_overlaps_mg`).
* Art. 28-A: negligent result-aggravated frames coincide with the intentional frame one step down (`art28A_ladder`).
* Art. 29-A d) lists art. 183 of Lei 23/2007, which art. 5 n.º 2 e) i) («184.º a 185.º-A») does not.
* TWA coimas (arts. 5, 7, 9, 10, 11) only give the class; amounts come from the Código do Trabalho frames
  (`Law.Trabalho.Contraordenacoes`), whereas agency coimas have fixed euro frames in this decree.

## Findings
* Art. 7 n.º 3: depends on the reading. The tiers are «Até 100 trabalhadores», «De 101 a 200
  trabalhadores», and so on, over the average of n.º 13 (the sum of the months «dividido por 12
  meses»), which need not be a whole number.
  - The bounds apply to the exact average: one between 100 and 101 (or 200 and 201, 300 and 301,
    1000 and 1001) is in no tier (`art7_tier_gap`).
  - The average is a number of workers, so a whole one, and the tiers are complete
    (`art7_integer_average_complete`). No gap. The act does not say how to round, and up or down can
    change the caução from 150 to 200 months (`art7_readings_differ`).

## Left out
Art. 5 n.º 1 e) content of the beneficial-owner regime; art. 6 n.os 1-2, 4 (documents, competence); art. 7 n.os 11-12
(release mechanics, except as Bool); art. 9 n.os 3-4; art. 10 n.os 4-8 (cross-references, recourse); art. 16 n.os 1-2,
4-6 content of documents (Bool); art. 18 n.º 7; art. 24 n.º 3; art. 25 n.º 3; art. 26 n.os 3-5; art. 27 n.º 4.
-/

namespace Law.Acts.DL_260_2009.P007

open Law
open Law.Trabalho.Contraordenacoes (Grav)

/-- Calendar months after `t`, day clamped to the target month's length. -/
def addMonths (t : Date) (k : Nat) : Date :=
  let m0 := t.m - 1 + k
  let y := t.y + m0 / 12
  let m := m0 % 12 + 1
  ⟨y, m, min t.d (Date.daysInMonth y m)⟩

/-- The later of two dates. -/
def laterOf (a b : Date) : Date := if a ≤ b then b else a

/-! ## Art. 5 — licence of a temporary-work agency (ETT) -/

/-- One partner, manager, director or administrator (or the sole trader) assessed for idoneidade. -/
structure Person where
  commercialCapacity : Bool          -- n.º 2 a)
  penalBanCP66or67 : Bool            -- n.º 2 b)
  bannedAsSecurityOrAccessory : Bool -- n.º 2 c)
  linkedToEntityWithDebts : Bool     -- n.º 2 d)
  convictedTraffickingCrimes : Bool  -- n.º 2 e) i): Lei 23/2007 arts. 184-185-A, CP 159-160
  lastLabourTaxCrimeConviction : Option Date  -- n.º 2 e) ii)
  lastVeryGraveLabourCO : Option Date         -- n.º 2 e) iii)

/-- `past` lies within the `n` years up to `now`. -/
def withinYears (n : Nat) (past now : Date) : Bool :=
  past.key ≤ now.key && now.key < past.key + n * 10000

/-- Source: DL 260/2009 [corpo] art. 5 n.º 2 (vigor 2023-05-01). Idoneidade of one person: capacity, no bans, no
link to an entity with debts, no trafficking conviction ever, no labour/contributive/tax crime conviction in the last
five years, no very serious labour contraordenação in the last two years. -/
def idoneo (now : Date) (p : Person) : Bool :=
  p.commercialCapacity && !p.penalBanCP66or67 && !p.bannedAsSecurityOrAccessory &&
  !p.linkedToEntityWithDebts && !p.convictedTraffickingCrimes &&
  (match p.lastLabourTaxCrimeConviction with | some d => !withinYears 5 d now | none => true) &&
  (match p.lastVeryGraveLabourCO with | some d => !withinYears 2 d now | none => true)

/-- Source: DL 260/2009 [corpo] art. 5 n.º 3 (vigor 2023-05-01). Idoneidade is required of every partner, manager,
director or administrator (or of the sole trader). -/
def firmIdonea (now : Date) (people : List Person) : Bool := people.all (idoneo now)

/-- Organisational facts of an ETT (art. 5 n.º 4). -/
structure TwaOrg where
  sufficientCompetentStaff : Bool     -- n.º 4 a) chapeau (judgment)
  permanentQuotaMet : Bool            -- n.º 4 a) i) (quota set by decreto regulamentar)
  directorFullTime : Bool             -- n.º 4 a) ii)
  directorHigherEducation : Bool
  directorHRExperienceMonths : Nat    -- n.º 5
  frontDeskFullTimeWorkers : Nat      -- n.º 4 a) iii)
  finAdminWorker : Bool               -- n.º 4 a) iv)
  accountingOutsourced : Bool
  workAndPublicSpaces : Bool          -- n.º 4 b) i)
  premisesVisited : Bool              -- "aferidos por visita prévia"
  exteriorIdentification : Bool       -- n.º 4 b) ii)

/-- Source: DL 260/2009 [corpo] art. 5 n.º 4 (vigor 2023-05-01); art. 5 n.º 5: "experiência profissional adequada
... dois anos de experiência na área de gestão de recursos humanos". Adequate organisational structure of an ETT. -/
def twaStructure (o : TwaOrg) : Bool :=
  o.sufficientCompetentStaff && o.permanentQuotaMet && o.directorFullTime && o.directorHigherEducation &&
  decide (24 ≤ o.directorHRExperienceMonths) && decide (1 ≤ o.frontDeskFullTimeWorkers) &&
  (o.finAdminWorker || o.accountingOutsourced) &&
  o.workAndPublicSpaces && o.premisesVisited && o.exteriorIdentification

/-- Source: DL 260/2009 [corpo] art. 5 n.º 1 (vigor 2023-05-01). The cumulative licence requirements a)-f). -/
def licenceGrantable (now : Date) (people : List Person) (o : TwaOrg)
    (contributiveRegular nameHasTrabalhoTemporario beneficialOwnerDeclared caucaoConstituted : Bool) : Bool :=
  firmIdonea now people && twaStructure o && contributiveRegular && nameHasTrabalhoTemporario &&
  beneficialOwnerDeclared && caucaoConstituted

/-- Source: DL 260/2009 [corpo] art. 5 n.º 6 (vigor 2023-05-01). Breach of n.º 4 is a muito grave contraordenação. -/
def art5n4BreachClass : Grav := .mg

/-- A trafficking conviction bars for ever; a labour/tax crime conviction only for five years. -/
theorem art5_trafficking_permanent_vs_window (p : Person) (now : Date)
    (h : p.convictedTraffickingCrimes = true) : idoneo now p = false := by
  simp [idoneo, h]

/-- One clean person makes no difference; a single non-idóneo partner blocks the whole firm (n.º 3). -/
theorem art5_one_bad_partner_blocks (now : Date) (p : Person) (ps : List Person)
    (h : idoneo now p = false) : firmIdonea now (p :: ps) = false := by
  simp [firmIdonea, List.all_cons, h]

/-! ## Art. 6 — licence procedure -/

/-- Source: DL 260/2009 [corpo] art. 6 n.º 3 (vigor 2023-05-01). Report and draft decision by the public employment
service at most 30 days after the application. -/
def reportDue (application : Date) : Date := application.addDays 30

/-- Source: DL 260/2009 [corpo] art. 6 n.º 5 (vigor 2023-05-01). After the despacho, the applicant has 30 days from
notification to prove the caução and the structure/premises it undertook to have. -/
def proofDue (notification : Date) : Date := notification.addDays 30

/-- Source: DL 260/2009 [corpo] art. 6 n.os 5-6 (vigor 2023-05-01). The licence is only issued after the proof; a
timely proof is one made within the 30 days. (The text attaches no express consequence to a late proof.) -/
def licenceIssued (notification : Date) (proof : Option Date) : Bool :=
  match proof with
  | some p => decide (p ≤ proofDue notification)
  | none => false

/-! ## Art. 7 — caução of the ETT -/

/-- Source: DL 260/2009 [corpo] art. 7 n.º 14 (vigor 2023-05-01). Monthly count = temporary workers at the start of
the month plus those hired during it. -/
def monthlyCount (atStart hiredDuring : Nat) : Nat := atStart + hiredDuring

/-- Source: DL 260/2009 [corpo] art. 7 n.º 13 (vigor 2023-05-01). Sum of the 12 monthly counts (the average is this
divided by 12). -/
def annualSum (counts : List Nat) : Nat := counts.foldl (· + ·) 0

/-- Source: DL 260/2009 [corpo] art. 7 n.º 3 (vigor 2023-05-01). Literal tiers in months of RMMG, over the monthly
sum `S` (average `S/12`): "Até 100" (avg ≤ 100), "De 101 a 200", "De 201 a 300", "De 301 a 1000", "De 1001 a
2000", "Mais de 2000". `none` = no tier applies. -/
def tierMonthsLiteral (S : Nat) : Option Nat :=
  if S ≤ 1200 then some 150
  else if 1212 ≤ S ∧ S ≤ 2400 then some 200
  else if 2412 ≤ S ∧ S ≤ 3600 then some 250
  else if 3612 ≤ S ∧ S ≤ 12000 then some 300
  else if 12012 ≤ S ∧ S ≤ 24000 then some 400
  else if 24000 < S then some 500
  else none

/-- Tiers applied to an integer average `a` (any rounding of the average feeds this). -/
def tierByAvg (a : Nat) : Nat :=
  if a ≤ 100 then 150 else if a ≤ 200 then 200 else if a ≤ 300 then 250
  else if a ≤ 1000 then 300 else if a ≤ 2000 then 400 else 500

/-- Source: DL 260/2009 [corpo] art. 7 n.º 3 (vigor 2023-05-01). Reading A: the average is rounded up. -/
def tierMonthsCeil (S : Nat) : Nat := tierByAvg ((S + 11) / 12)

/-- Source: DL 260/2009 [corpo] art. 7 n.º 3 (vigor 2023-05-01). Reading B: the average is rounded down. -/
def tierMonthsFloor (S : Nat) : Nat := tierByAvg (S / 12)

/-- Source: DL 260/2009 [corpo] art. 7 n.os 1 e 3 a)-f) (vigor 2023-05-01). Caução = months of RMMG plus the TCG on
that value, in 10⁻⁵ cent (rmmg in cents, tcg in milli-percent). -/
def caucaoScaled (months : Nat) (rmmg : Cents) (tcg : Rate) : Int := months * rmmg * (100000 + tcg)

/-- Source: DL 260/2009 [corpo] art. 7 n.º 1 (vigor 2023-05-01). Initial caução: 150 months of RMMG plus TCG. -/
def initialCaucao (rmmg : Cents) (tcg : Rate) : Int := caucaoScaled 150 rmmg tcg

/-- Source: DL 260/2009 [corpo] art. 7 n.º 7 (vigor 2023-05-01). If credits were paid through the caução last year,
it must be raised to at least 15 % of that year's wage mass of temporary workers (read as a floor). -/
def requiredCaucao (tierMonths : Nat) (rmmg : Cents) (tcg : Rate) (paidFromCaucaoLastYear : Bool)
    (wageMass : Cents) : Int :=
  let base := caucaoScaled tierMonths rmmg tcg
  if paidFromCaucaoLastYear then max base (wageMass * 15000) else base

/-- Source: DL 260/2009 [corpo] art. 7 n.º 4 (vigor 2023-05-01). Update by the end of the first quarter, or 30 days
after the publication of the RMMG diploma if later. -/
def updateDeadline (year : Nat) (rmmgPublication : Option Date) : Date :=
  match rmmgPublication with
  | some p => laterOf ⟨year, 3, 31⟩ (p.addDays 30)
  | none => ⟨year, 3, 31⟩

/-- Source: DL 260/2009 [corpo] art. 7 n.os 5, 8 e 9 (vigor 2023-05-01). Headcount and wage-mass communications by
31 January; reinforcement by the end of the first quarter. -/
def communicationDeadline (year : Nat) : Date := ⟨year, 1, 31⟩
def reinforcementDeadline (year : Nat) : Date := ⟨year, 3, 31⟩

/-- Source: DL 260/2009 [corpo] art. 7 n.º 6 (vigor 2023-05-01). Without the communication, the service repositions
the firm on the basis of social-security pay declarations. -/
def sumUsedForTier (communicated : Option Nat) (fromSSDeclarations : Nat) : Nat :=
  communicated.getD fromSSDeclarations

/-- Source: DL 260/2009 [corpo] art. 7 n.º 10 (vigor 2023-05-01). Proof of reconstitution within 30 days of notice. -/
def reconstitutionDue (notice : Date) : Date := notice.addDays 30

/-- Paragraphs of art. 7 that are sanctioned. -/
inductive Art7Para | n1 | n2 | n4 | n5 | n7 | n8 | n9 | n10 | other
  deriving DecidableEq, Repr

/-- Source: DL 260/2009 [corpo] art. 7 n.º 15 (vigor 2023-05-01). Muito grave for n.º 1; grave for n.os 2, 4, 5, 7-10. -/
def art7BreachClass : Art7Para → Option Grav
  | .n1 => some .mg
  | .n2 | .n4 | .n5 | .n7 | .n8 | .n9 | .n10 => some .grave
  | .other => none

/-- The initial caução of n.º 1 equals the lowest tier of n.º 3 a). -/
theorem art7_initial_is_lowest_tier (rmmg : Cents) (tcg : Rate) :
    initialCaucao rmmg tcg = caucaoScaled (tierMonthsCeil 0) rmmg tcg := by
  simp [initialCaucao, tierMonthsCeil, tierByAvg]

/-- Finding that depends on the reading: if the bounds apply to the exact average, one between 100
and 101 is in no tier (sum 1206 = average 100.5). With the average as a whole number of workers
there is no gap. -/
theorem art7_tier_gap : tierMonthsLiteral 1206 = none ∧ tierMonthsLiteral 2406 = none ∧
    tierMonthsLiteral 3606 = none ∧ tierMonthsLiteral 12006 = none := by decide

/-- Whenever the average is an integer the literal tiers are complete and agree with both roundings. -/
theorem art7_integer_average_complete (k : Nat) :
    tierMonthsLiteral (12 * k) = some (tierByAvg k) := by
  unfold tierMonthsLiteral tierByAvg
  repeat (first | (split <;> try omega) | rfl)
  all_goals (first | rfl | omega)

/-- With a whole average, the act does not say how to round: down or up gives 150 or 200 months of
RMMG for the same sum. -/
theorem art7_readings_differ : tierMonthsFloor 1206 = 150 ∧ tierMonthsCeil 1206 = 200 := by decide

/-- Under either rounding the tier is monotone in the headcount sum. -/
theorem tierByAvg_mono (a b : Nat) (h : a ≤ b) : tierByAvg a ≤ tierByAvg b := by
  unfold tierByAvg
  repeat (first | (split <;> try omega))
  all_goals omega

theorem art7_ceil_mono (S T : Nat) (h : S ≤ T) : tierMonthsCeil S ≤ tierMonthsCeil T :=
  tierByAvg_mono _ _ (Nat.div_le_div_right (by omega))

/-- The 15 % reinforcement never lowers the caução below the tier amount. -/
theorem art7_reinforcement_floor (m : Nat) (rmmg : Cents) (tcg : Rate) (paid : Bool) (mass : Cents) :
    caucaoScaled m rmmg tcg ≤ requiredCaucao m rmmg tcg paid mass := by
  unfold requiredCaucao; cases paid <;> simp [Int.le_max_left]

/-! ## Art. 9 — duties of the ETT -/

inductive Art9Duty | n1Communications | n2aLicenceNumber | n2bSSRegistration | n2cConsularList | n4DataProtection
  deriving DecidableEq, Repr

/-- Source: DL 260/2009 [corpo] art. 9 n.º 5 (vigor 2023-05-01). Grave for n.º 1 and n.º 2 b), c); leve for n.º 2 a);
n.º 4 is not sanctioned here. -/
def art9BreachClass : Art9Duty → Option Grav
  | .n1Communications | .n2bSSRegistration | .n2cConsularList => some .grave
  | .n2aLicenceNumber => some .leve
  | .n4DataProtection => none

/-- Source: DL 260/2009 [corpo] art. 9 n.º 2 c) (vigor 2023-05-01). List of workers sent abroad in the previous
semester: by 15 July (first semester) or 15 January of the next year (second semester). -/
def consularListDeadline (year : Nat) (firstSemester : Bool) : Date :=
  if firstSemester then ⟨year, 7, 15⟩ else ⟨year + 1, 1, 15⟩

/-! ## Art. 10 — work abroad -/

/-- Source: DL 260/2009 [corpo] art. 10 n.º 1 a) (vigor 2014-03-13). Specific caução, in tenths of a cent: 10 % of
the pay for the expected duration with a floor of two months' pay, or the whole pay if the contract lasts less than
two months, plus the repatriation travel cost. -/
def foreignCaucao10 (totalPay monthlyPay travel : Cents) (shorterThanTwoMonths : Bool) : Int :=
  (if shorterThanTwoMonths then 10 * totalPay else max totalPay (20 * monthlyPay)) + 10 * travel

/-- Source: DL 260/2009 [corpo] art. 10 n.º 2 (vigor 2014-03-13). The specific caução is not required if no credits
were paid through the art. 7 caução in the previous 36 months (or since the start, for younger firms). -/
def foreignCaucaoRequired (now start : Date) (art7Payments : List Date) : Bool :=
  art7Payments.any (fun p => decide (start ≤ p) && decide (now < addMonths p 36) && decide (p ≤ now))

/-- Same test without the "desde o início" clause. -/
def foreignCaucaoRequired36 (now : Date) (art7Payments : List Date) : Bool :=
  art7Payments.any (fun p => decide (now < addMonths p 36) && decide (p ≤ now))

/-- Source: DL 260/2009 [corpo] art. 10 n.º 3 (vigor 2014-03-13). Notice to the labour inspectorate at least five days
before the posting. -/
def foreignNoticeTimely (notice posting : Date) : Bool := decide (notice.toDays + 5 ≤ posting.toDays)

/-- Source: DL 260/2009 [corpo] art. 10 n.º 9 (vigor 2014-03-13). Grave for n.º 1, leve for n.º 3. -/
def art10BreachClass (para : Nat) : Option Grav :=
  if para = 1 then some .grave else if para = 3 then some .leve else none

/-- At exactly two months the two branches meet: floor of two months' pay = whole pay. -/
theorem art10_continuous_at_two_months (monthly travel : Int) (h : 0 ≤ monthly) :
    foreignCaucao10 (2 * monthly) monthly travel false = foreignCaucao10 (2 * monthly) monthly travel true := by
  show max (2 * monthly) (20 * monthly) + 10 * travel = 10 * (2 * monthly) + 10 * travel
  have : 2 * monthly ≤ 20 * monthly := by omega
  rw [Int.max_eq_right this]; omega

/-- The "since the start" clause adds nothing once payments are dated after the start. -/
theorem art10_young_firm_redundant (now start : Date) (ps : List Date) (h : ps.all (fun p => decide (start ≤ p))) :
    foreignCaucaoRequired now start ps = foreignCaucaoRequired36 now ps := by
  induction ps with
  | nil => rfl
  | cons p ps ih =>
    simp only [List.all_cons, Bool.and_eq_true] at h
    simp only [foreignCaucaoRequired, foreignCaucaoRequired36, List.any_cons] at *
    rw [ih h.2, h.1]; simp

/-! ## Art. 11 n.º 2 — full-time staff -/

/-- Source: DL 260/2009 [corpo] art. 11 n.º 2 (vigor 2023-05-01); art. 11 n.º 5. Minimum full-time staff: 1 % of the
average temporary workers of the previous year (`S/12`, rounded up), or 50 when the average exceeds 5000. Breach is
grave. -/
def minFullTimeStaff (S : Nat) : Nat := if 60000 < S then 50 else (S + 1199) / 1200

def art11BreachClass : Grav := .grave

/-- The cap is continuous: the requirement never exceeds 50 and is monotone in the headcount. -/
theorem art11_le_50 (S : Nat) : minFullTimeStaff S ≤ 50 := by
  unfold minFullTimeStaff; split <;> omega

theorem art11_mono (S T : Nat) (h : S ≤ T) : minFullTimeStaff S ≤ minFullTimeStaff T := by
  unfold minFullTimeStaff; split <;> split <;> omega

/-! ## Art. 12 — suspension and cessation -/

/-- Source: DL 260/2009 [corpo] art. 12 n.º 1 (vigor 2023-05-01). Suspension lasts two months. -/
def suspensionEnd (start : Date) : Date := addMonths start 2

inductive SuspensionOutcome | reinstated (on : Date) | revoked
  deriving DecidableEq, Repr

/-- Source: DL 260/2009 [corpo] art. 12 n.os 3-4 (vigor 2023-05-01). Proof of the missing requirements within the two
months ends the suspension; otherwise the minister revokes the licence (on proposal of the service). -/
def suspensionOutcome (start : Date) (proof : Option Date) : SuspensionOutcome :=
  match proof with
  | some p => if start ≤ p ∧ p ≤ suspensionEnd start then .reinstated p else .revoked
  | none => .revoked

/-- Source: DL 260/2009 [corpo] art. 12 n.º 2 (vigor 2023-05-01). Activity during the suspension = unlicensed. -/
def unlicensedDuringSuspension (start : Date) (proof : Option Date) (activity : Date) : Bool :=
  let stop := match suspensionOutcome start proof with
    | .reinstated p => p
    | .revoked => suspensionEnd start
  decide (start ≤ activity) && decide (activity < stop)

/-- Source: DL 260/2009 [corpo] art. 12 n.º 5 (vigor 2023-05-01). The licence lapses after 12 months without
activity, unless the stop is due to a prohibition or interdiction. -/
def licenceLapses (inactiveMonths : Nat) (dueToProhibition : Bool) : Bool :=
  decide (12 ≤ inactiveMonths) && !dueToProhibition

/-- Source: DL 260/2009 [corpo] art. 12 n.º 6 (vigor 2023-05-01). The alvará must be returned on change or cessation. -/
def mustReturnAlvara (termChanged ceased : Bool) : Bool := termChanged || ceased

/-! ## Art. 32 — closure order -/

/-- Source: DL 260/2009 [corpo] art. 32 n.º 1 (vigor 1900-01-01). Activity without a licence or with a suspended
licence is also punishable with closure of the establishment until regularised. -/
def closureAvailable (licensed suspended : Bool) : Bool := !licensed || suspended

/-- Proof within the two months always ends the suspension; with no proof the licence is always revoked. -/
theorem art12_no_proof_revoked (start : Date) : suspensionOutcome start none = .revoked := rfl

/-! ## Agency coima frames (arts. 14, 16, 23-28-B) -/

inductive Subject | singular | colectiva
  deriving DecidableEq, Repr

structure CoimaFrame where
  lo : Cents
  hi : Cents
  deriving DecidableEq, Repr

/-- Source: DL 260/2009 [corpo] art. 23 n.os 4-6 (vigor 2015-11-01). Agency frames in cents: muito grave 2800 to 6000
or 12 000; grave 1200 to 2600 or 4000; leve 300 to 600 or 1200 (singular / colectiva; shared minimum). -/
def agencyFrame : Grav → Subject → CoimaFrame
  | .mg, .singular => ⟨280000, 600000⟩
  | .mg, .colectiva => ⟨280000, 1200000⟩
  | .grave, .singular => ⟨120000, 260000⟩
  | .grave, .colectiva => ⟨120000, 400000⟩
  | .leve, .singular => ⟨30000, 60000⟩
  | .leve, .colectiva => ⟨30000, 120000⟩

theorem agencyFrame_wf : ∀ g s, (agencyFrame g s).lo ≤ (agencyFrame g s).hi := by
  intro g s; cases g <;> cases s <;> decide

theorem grave_colectiva_overlaps_mg :
    (agencyFrame .mg .colectiva).lo < (agencyFrame .grave .colectiva).hi := by decide

/-- Source: DL 260/2009 [corpo] art. 14 n.os 1-4 (vigor 2014-03-13). The agency's object is one or more of the listed
services; it must perform them itself (no subcontracting), else muito grave. -/
inductive AgencyService | receiveOffers | registerCandidates | placeCandidates | selectionGuidanceTraining
  deriving DecidableEq, Repr

def validObject (services : List AgencyService) : Bool := !services.isEmpty
def art14Breach (subcontracts : Bool) : Option Grav := if subcontracts then some .mg else none

/-- Source: DL 260/2009 [corpo] art. 23 n.º 1 (vigor 2015-11-01); n.os 4-6. Class for each alínea of n.º 1; h) is
not sanctioned. -/
inductive Art23Al | a | b | c | d | e | f | g | h
  deriving DecidableEq, Repr

def art23Class : Art23Al → Option Grav
  | .b | .g => some .mg
  | .a | .e | .f => some .grave
  | .c | .d => some .leve
  | .h => none

/-- Source: DL 260/2009 [corpo] art. 23 n.os 1 f) e 2 (vigor 2015-11-01). Visa costs of seafarers fall on the shipowner;
medical and professional certificates on the seafarer; nothing may be charged to a candidate otherwise. -/
inductive Cost | seafarerVisa | seafarerCertificate | otherCandidateCharge
  deriving DecidableEq, Repr
def chargeableToCandidate : Cost → Bool
  | .seafarerCertificate => true
  | _ => false

/-- Breaches by an agency, with the paragraph violated. -/
inductive Breach
  | art14n3
  | art16n7
  | art16n8 (contributiveGround : Bool)
  | art23 (al : Art23Al)
  | art24
  | art25n1
  | art25n2
  | art26n1
  | art27
  | art28
  | art28B
  deriving DecidableEq, Repr

/-- Source: DL 260/2009 [corpo] art. 16 n.os 7-8 (vigor 2023-05-01); art. 24 n.º 6 (vigor 2023-05-01); art. 25 n.os
4-5 (vigor 2014-03-13); art. 26 n.º 6 (vigor 2023-05-01); art. 27 n.º 5 (vigor 2023-05-01); art. 28 n.º 4 (vigor
2015-11-01); art. 28-B (vigor 2023-05-01). Class of each agency breach. -/
def breachClass : Breach → Option Grav
  | .art14n3 | .art16n7 | .art16n8 _ | .art27 | .art28B => some .mg
  | .art23 al => art23Class al
  | .art24 | .art25n2 | .art26n1 | .art28 => some .grave
  | .art25n1 => some .leve

def breachFrame (b : Breach) (s : Subject) : Option CoimaFrame := (breachClass b).map (agencyFrame · s)

/-- Source: DL 260/2009 [corpo] art. 28-B (vigor 2023-05-01). Recruitment through an agency that did not comply with
art. 16 n.os 1, 2 or 4 is imputable to both the employer and the agency. -/
def art28BLiable (agencyCommunicated : Bool) : List String :=
  if agencyCommunicated then [] else ["employer", "agency"]

/-- Source: DL 260/2009 [corpo] art. 22 n.º 1 (vigor 2023-05-01). Grounds for temporary interdiction: art. 14 n.º 3,
art. 16 n.º 8, art. 23 n.º 1 f), art. 26 n.º 1, art. 28 n.º 1. -/
def interdictionGround : Breach → Bool
  | .art14n3 | .art16n8 _ | .art23 .f | .art26n1 | .art28 => true
  | _ => false

/-- Source: DL 260/2009 [corpo] art. 16 n.º 9 (vigor 2023-05-01); art. 22 n.º 2 (vigor 2023-05-01). No coima (or
interdiction) for an irregular contributive situation while an instalment request is pending. -/
def mayCondemn (contributiveGround instalmentPending : Bool) : Bool := !(contributiveGround && instalmentPending)

/-- Source: DL 260/2009 [corpo] art. 22 n.º 3 (vigor 2023-05-01). Interdiction communicated within 10 days of the
final decision. -/
def interdictionCommunicationDue (decision : Date) : Date := decision.addDays 10

theorem art22_mg_without_interdiction :
    breachClass .art27 = some .mg ∧ interdictionGround .art27 = false ∧
    breachClass .art28 = some .grave ∧ interdictionGround .art28 = true := by decide

/-! ## Art. 16 — mera comunicação prévia of an agency -/

/-- Source: DL 260/2009 [corpo] art. 16 n.º 3 (vigor 2023-05-01). Adequate structure of an agency. -/
def agencyStructure (sufficientCompetentStaff : Bool) (frontDeskFullTime : Nat)
    (accountingWorker accountingOutsourced spaces exteriorIdentification : Bool) : Bool :=
  sufficientCompetentStaff && decide (1 ≤ frontDeskFullTime) && (accountingWorker || accountingOutsourced) &&
  spaces && exteriorIdentification

/-- Source: DL 260/2009 [corpo] art. 16 n.º 2 (vigor 2023-05-01). Documents attached by an agency established in
Portugal: idoneidade (art. 5 n.os 2-3) and beneficial owner, contributive status, the caução if it chose one, and
adequate structure. -/
def communicationComplete (now : Date) (people : List Person) (beneficialOwner contributiveRegular : Bool)
    (optedForCaucao caucaoProved : Bool) (structureOk : Bool) : Bool :=
  firmIdonea now people && beneficialOwner && contributiveRegular && (!optedForCaucao || caucaoProved) && structureOk

/-- An ETT structure (art. 5 n.º 4) is always an adequate agency structure (art. 16 n.º 3). -/
theorem twa_structure_implies_agency (o : TwaOrg) (h : twaStructure o = true) :
    agencyStructure o.sufficientCompetentStaff o.frontDeskFullTimeWorkers o.finAdminWorker
      o.accountingOutsourced o.workAndPublicSpaces o.exteriorIdentification = true := by
  simp only [twaStructure, agencyStructure, Bool.and_eq_true, decide_eq_true_eq] at *
  obtain ⟨⟨⟨⟨⟨⟨⟨⟨⟨h1, _⟩, _⟩, _⟩, _⟩, h5⟩, h6⟩, h7⟩, _⟩, h9⟩ := h
  exact ⟨⟨⟨⟨h1, h5⟩, h6⟩, h7⟩, h9⟩

/-! ## Art. 18 — optional agency caução -/

/-- Source: DL 260/2009 [corpo] art. 18 n.os 1, 3, 5, 6 (vigor 2014-03-13). Optional caução of at least 13 RMMG,
updated by 31 January or 30 days after the RMMG diploma if later; on request, released net of payments made. -/
def agencyCaucaoValid (amount rmmg : Cents) : Bool := decide (13 * rmmg ≤ amount)
def agencyCaucaoUpdateDeadline (year : Nat) (rmmgPublication : Option Date) : Date :=
  match rmmgPublication with
  | some p => laterOf ⟨year, 1, 31⟩ (p.addDays 30)
  | none => ⟨year, 1, 31⟩
def agencyCaucaoRelease (amount paid : Cents) : Cents := max 0 (amount - paid)

/-! ## Arts. 24-27 — deadlines and liabilities -/

/-- Source: DL 260/2009 [corpo] art. 24 n.os 1-2 (vigor 2023-05-01). Changes and cessation within 15 days; annual
lists by 15 January; placement abroad notified at least 15 days before departure. -/
def changeCommunicationDue (event : Date) : Date := event.addDays 15
def annualListDue (year : Nat) : Date := ⟨year, 1, 15⟩
def abroadNoticeTimely (notice departure : Date) : Bool := decide (notice.toDays + 15 ≤ departure.toDays)

/-- Source: DL 260/2009 [corpo] art. 25 n.os 1-2 (vigor 2014-03-13). Rights of the candidate: breach of n.º 1
(information on methods, tests, recipients, bargaining) is leve, of n.º 2 is grave. -/
def art25Class (para : Nat) : Option Grav :=
  if para = 1 then breachClass .art25n1 else if para = 2 then breachClass .art25n2 else none

/-- Source: DL 260/2009 [corpo] art. 26 n.º 7 (vigor 2023-05-01). On a breach of the veracity rule (n.º 1 a)), the
agency is subsidiarily liable for unpaid labour credits of the worker it selected, in the six months after placement. -/
def subsidiarilyLiable (veracityBreached : Bool) (placement creditDate : Date) : Bool :=
  veracityBreached && decide (placement ≤ creditDate) && decide (creditDate ≤ addMonths placement 6)

/-- Source: DL 260/2009 [corpo] art. 27 n.º 3 (vigor 2023-05-01). In placements abroad, the agency must repatriate the
candidate when the contract (or promise) is breached for a cause not imputable to the candidate, up to six months
after placement. -/
def repatriationDuty (abroad notImputableToCandidate : Bool) (placement breach : Date) : Bool :=
  abroad && notImputableToCandidate && decide (placement ≤ breach) && decide (breach ≤ addMonths placement 6)

/-- Source: DL 260/2009 [corpo] art. 28 n.os 1-4 (vigor 2015-11-01). Written information duty (all agencies operating
in Portugal, whatever the law chosen); for placements abroad it must cover health/housing access, repatriation and the
caução. Breach is grave. -/
def informationComplete (abroad healthHousing repatriation caucao generalInfo : Bool) : Bool :=
  generalInfo && (!abroad || (healthHousing && repatriation && caucao))

/-! ## Art. 28-A — non-repatriation crime -/

inductive Mens | dolo | negligence
  deriving DecidableEq, Repr
inductive Outcome | danger | grievousInjury | death
  deriving DecidableEq, Repr

/-- Prison frame in years; `lo = none` where the article gives only a maximum ("até 3 anos"). -/
structure PrisonFrame where
  lo : Option Nat
  hi : Nat
  deriving DecidableEq, Repr

/-- Source: DL 260/2009 [corpo] art. 28-A n.os 1-4 (vigor 2014-03-13). Frames: 1-5 (dolo), up to 3 (negligence);
grievous injury 2-8 / 1-5; death 3-10 / 2-8. -/
def frame28A : Mens → Outcome → PrisonFrame
  | .dolo, .danger => ⟨some 1, 5⟩
  | .negligence, .danger => ⟨none, 3⟩
  | .dolo, .grievousInjury => ⟨some 2, 8⟩
  | .negligence, .grievousInjury => ⟨some 1, 5⟩
  | .dolo, .death => ⟨some 3, 10⟩
  | .negligence, .death => ⟨some 2, 8⟩

def Outcome.rank : Outcome → Nat | .danger => 0 | .grievousInjury => 1 | .death => 2

theorem art28A_mono_outcome : ∀ m o o', o.rank ≤ o'.rank → (frame28A m o).hi ≤ (frame28A m o').hi := by
  intro m o o' h; cases m <;> cases o <;> cases o' <;> simp_all [Outcome.rank, frame28A]

theorem art28A_dolo_ge_negligence : ∀ o, (frame28A .negligence o).hi ≤ (frame28A .dolo o).hi := by
  intro o; cases o <;> decide

theorem art28A_ladder : frame28A .negligence .grievousInjury = frame28A .dolo .danger ∧
    frame28A .negligence .death = frame28A .dolo .grievousInjury := by decide

/-! ## Art. 29-A — activity ban -/

inductive CrimeSource | thisDecree | codigoTrabalho (art : Nat) | codigoPenal (art : Nat) | lei23_2007 (art : String)
  deriving DecidableEq, Repr

/-- Source: DL 260/2009 [corpo] art. 29-A (vigor 1900-01-01). Crimes that allow a ban on activity in an ETT or agency
(as partner, administrator or worker) for 2 to 10 years, weighed by gravity and connection with the function. -/
def banEligible : CrimeSource → Bool
  | .thisDecree => true
  | .codigoTrabalho a => [82, 83, 316, 407, 459, 543, 545, 547].contains a
  | .codigoPenal a => [159, 160].contains a
  | .lei23_2007 a => ["183", "184", "185", "185-A"].contains a

def banYearsAdmissible (c : CrimeSource) (years : Nat) (seriousAndConnected : Bool) : Bool :=
  banEligible c && seriousAndConnected && decide (2 ≤ years) && decide (years ≤ 10)

/-! ## Arts. 33 and 36 — transitional rule, entry into force -/

/-- Publication date, from the DB header of DL 260/2009 (Diário da República n.º 187/2009, 2009-09-25). -/
def publication : Date := ⟨2009, 9, 25⟩

/-- Source: DL 260/2009 [corpo] art. 36 (vigor 1900-01-01). Entry into force 30 days after publication. -/
def entryIntoForce : Date := publication.addDays 30

/-- Source: DL 260/2009 [corpo] art. 33 n.os 1-2 (vigor 1900-01-01). Agencies already operating had 90 days from entry
into force to adapt; failure determines cessation of activity. -/
def adaptationDeadline : Date := entryIntoForce.addDays 90
def mustCease (adaptedOn : Option Date) : Bool :=
  match adaptedOn with
  | some d => decide (adaptationDeadline < d)
  | none => true

theorem art36_art33_dates : entryIntoForce = ⟨2009, 10, 25⟩ ∧ adaptationDeadline = ⟨2010, 1, 23⟩ := by decide +kernel

end Law.Acts.DL_260_2009.P007
