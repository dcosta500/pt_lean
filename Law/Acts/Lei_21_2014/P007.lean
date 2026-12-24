import Law.Common
import Law.Prazos.Counting

/-!
# Lei 21/2014 (Lei da investigação clínica), articles 7, 12, 16, 17, 18, 19, 21, 22, 26, 27, 30, 33, 34, 39, 45,
47, 55, 56

## Articles formalized
* 7 (participantes menores): the cumulative conditions of n.º 1 (consent by age, adequate information, respect of
  refusal), the CEC dispensation of n.º 3 for non-interventional studies, the extra conditions of n.º 2 for
  interventional studies, and the bar of n.º 4 (with the n.º 5 articulation with the attending doctor).
* 12 (centro de estudo clínico): the 15-day decision period on the financial contract, approval before the CEC
  opinion under condition, and the start of effects (n.º 3).
* 16 + 17 (parecer; suspensão e prorrogação): which committee is the CEC, the 30-day opinion period, the single
  suspension for complementary information, the +20 and +50 day extensions for gene / somatic cell / GMO medicines
  and the absence of any period for xenogenic cell therapy; 16 n.º 9 (CNPD 30 days).
* 18 (alterações ao protocolo): which modifications need a CEC opinion, the 20-day opinion period, and when the
  sponsor may proceed after objections of INFARMED (n.ºs 5-6).
* 19 (conclusão): 90 days (15 if early termination of a regulated study), 12 months, 30 days, three years, and
  INFARMED's 15-day transmission on early termination for safety (n.º 7).
* 21 (suspensão ou revogação): who may suspend or revoke, on which grounds, and the seven-day written hearing
  except in urgency.
* 22 (acontecimentos adversos): 24 hours (one day), five days, seven / two / seven days, eight days
  after the seven, 15 days.
* 26 + 27 (autorização de ensaios clínicos): the 30-day period with the two single suspensions, rejection when the
  sponsor does not modify after objections, express authorisation (always / at INFARMED's discretion), the +20 / +50
  day extensions, no period for xenogenic cell therapy, and the ban on germ-line modifications.
* 30 (farmacêutico): 10-year retention of the register and the conditions for no further control (n.º 3).
* 33 (dispositivos médicos): authorisation vs. CEC opinion + notification by device class, and the 30-day
  procedure with its suspensions.
* 34 (cosméticos): start 30 days after notification unless an unfavourable decision is notified within that period.
* 39 (RNEC): registration no later than the opinion / authorisation request (n.º 6), publications within 30 days
  (n.º 7), public database within three years (n.º 3 m)).
* 45 (contraordenações): coima frames for natural and legal persons; attempt and negligence punishable.
* 47 (destino das coimas): the 60 / 30 / 10 split and the reversion of the IGAS share.
* 55, 56: entry into force 60 days after publication (2014-04-16, from the DB header) and regulation within 120 days
  of entry into force.

## Modelling choices and readings
* General rule, art. 52 (vigor 2015-08-03): «1 - À contagem dos prazos previstos na presente lei são
  aplicáveis as regras estabelecidas no Código do Procedimento Administrativo. 2 - Sem prejuízo do
  disposto no número anterior, na contagem dos prazos previstos no artigo 22.º incluem-se os
  sábados, domingos e feriados.»
* By DL 4/2015 [anexo] art. 87 the day of the event is not counted (b)), the period is suspended on
  Saturdays, Sundays and holidays (c)), 24 hours are one day (e)), and an end on a day on which the
  service is closed moves to the next working day (f)). So every period in days is counted by
  `cpaEnd`, except those of 22 and the «sete dias consecutivos» of 21 n.º 2 (`fimSeguidos`).
* Art. 52 n.º 2 changes only the days that count: the ends of 22 n.ºs 5, 6 and 9 (reports to the CEC
  and the authorities) still move. Those of 22 n.ºs 1 and 2 do not: the investigator writes to the
  sponsor, not to a service.
* The months and years of 19 n.ºs 3 and 5 and 39 n.º 3 m) end on the same day of the last month, or
  on its last day (`Law.Prazos.addMonths`), and that end moves. The 10 years of 30 n.º 2 are a
  duration, and the 60 days of 56 are the vacatio: neither end moves, and it may be a Sunday or a
  holiday.
* A single suspension (17 n.º 1, 26 n.º 3, 33 n.º 6) is modelled as an optional pair (request day, receipt day);
  "uma única vez" is enforced by the type (at most one pair). The days used before the request are
  kept, and the others are counted from the receipt (`fimSuspenso`). A request made after the end of
  the period is not «no decurso do prazo» and suspends nothing.
* 7 n.º 2 b): "sendo essencial para validar dados..." is read as attached to the second branch ("apenas possa ser
  realizado em menores e comporte benefícios diretos para o grupo"), not to the "relação direta" branch.
* 7 n.º 3 lets the CEC dispense n.º 1 a)-c) only "nos estudos clínicos sem intervenção"; for interventional studies
  n.º 2 a) re-imports n.º 1 in full, so the dispensation never reaches them (`dispensation_not_for_interventional`).
* 17 n.º 3 ("O prazo referido no número anterior") is read as extending only the n.º 2 period, so the +50 days are
  available only for gene / somatic cell / GMO medicines; same for 27 n.º 4 with 27 n.º 3.
* 18 n.º 1: the "exceto se" cases (safety impact, change of the scientific interpretation) are the modifications that
  need a CEC opinion (n.º 2). A modification that alters the conditions assessed under art. 5 n.º 1 is not
  "permitted" by n.º 1 at all; we treat it as also requiring the opinion (conservative reading, `needsCECOpinion`).
* Judgment facts ("razões objetivas", "urgência", "potencial prejuízo", adequate information) are `Bool` inputs.

## Findings
None.

## Notes
* 19 n.º 5 counts the three years for the public database from "a conclusão da participação do último participante";
  39 n.º 3 m) from "a conclusão do estudo clínico registado". Both use three years; the start events coincide on the
  usual reading, so no finding.
* 19 n.º 7 covers trials and device studies only, while n.º 6 also covers cosmetics; this is a scope choice.
* 22 n.ºs 5 a) + 6: the eight days of the follow-up on fatal SUSARs run from the end of the seven,
  so the follow-up is never due before the report on other SUSARs of n.º 9 (15 days), and is due on
  the same day unless the seven days end on a closed day (`fatal_followup_equals_other_susar`).
* 33 n.º 4 says "Para efeitos do disposto no número anterior" (n.º 3, the other classes) but then regulates the
  sponsor of class III / implantable / long-term invasive devices and "o pedido de autorização ou a notificação,
  quando aplicável": the reference evidently covers n.ºs 2 and 3 together; procedural only (annex VIII / XV of
  DL 145/2009, not read), no effect on who needs authorisation.
* 47 n.º 2 writes "o IGAS" where n.º 1 c) writes "a IGAS"; drafting slip.
* 27 n.º 3 refers to "o prazo de 30 dias para a autorização", i.e. art. 26 n.º 2.

## Left out
The competences listed in 12 n.º 1 a), c), d), the contents of the opinion (16 n.ºs 4-8), the application contents
(26 n.º 1), the pharmacist's duties 30 n.º 1, RNEC objectives other than m) and its coordination (39 n.ºs 1-5, 8, 9),
the identification by code number (22 n.º 3), guidance-issuing powers (18 n.º 7, 22 n.º 11), the reference to the
GMO regimes (27 n.º 7) and to DL 145/2009 conditions (33 n.º 1).
-/

namespace Law.Acts.Lei_21_2014.P007

open Law
open Law.Prazos (Cal addC_mono_k addMonths cpaEnd cpa_ge_cont pt roll roll_ge roll_mono roll_self)

/-! ## Article 52 — counting of periods -/

/-- Source: Lei 21/2014 [corpo] art. 52 (vigor 2015-08-03). Last day of `dias` consecutive days from
day `inicio`, for an act before a service: 22 (n.º 2 of art. 52) and 21 n.º 2 (its own words). -/
def fimSeguidos (C : Cal) (inicio dias : Nat) : Nat := roll C.opn (inicio + dias)

/-- Days that count for the CPA after day `a` and until day `b`. -/
def uteisEntre (C : Cal) (a b : Nat) : Nat :=
  ((List.range (b - a)).filter (fun i => C.biz (a + 1 + i))).length

/-- Source: Lei 21/2014 [corpo] art. 52 n.º 1 (vigor 2015-08-03), art. 17 n.º 1, art. 26 n.ºs 3 and
4, and art. 33 n.ºs 6 and 7. Last day of `dias` days from `inicio` with suspensions (request day,
receipt day) in chronological order. -/
def fimSuspenso (C : Cal) (inicio dias : Nat) : List (Nat × Nat) → Nat
  | [] => cpaEnd C false inicio dias
  | (pedido, rececao) :: resto =>
    if pedido ≤ cpaEnd C false inicio dias then
      fimSuspenso C (max inicio rececao) (dias - uteisEntre C inicio pedido) resto
    else fimSuspenso C inicio dias resto

/-- Requested on Monday 9 March 2026, five counted days after Monday 2, and received on Friday 20:
the other 25 days are counted from the 20th. -/
example : fimSuspenso pt (Date.toDays ⟨2026, 3, 2⟩) 30
      [(Date.toDays ⟨2026, 3, 9⟩, Date.toDays ⟨2026, 3, 20⟩)] =
    cpaEnd pt false (Date.toDays ⟨2026, 3, 20⟩) 25 := by
  decide +kernel

/-! ## Article 7 — minors -/

structure MinorCase where
  age : Nat
  interventional : Bool
  minorConsent : Bool          -- consent of the minor
  repConsent : Bool            -- consent of the legal representative
  adequatelyInformed : Bool    -- n.º 1 b)
  refusalRespected : Bool      -- n.º 1 c)
  cecDispensation : Bool       -- n.º 3: reasoned, exceptional dispensation by the CEC
  directRelation : Bool        -- n.º 2 b) first branch
  onlyInMinors : Bool          -- n.º 2 b) second branch
  groupBenefit : Bool
  essentialForValidation : Bool
  preventiveDesign : Bool      -- n.º 2 c)
  riskThresholdFixed : Bool    -- n.º 2 c) "limiar do risco ... fixados e objeto de permanente verificação"
  inCareMeasure : Bool         -- n.º 4 acolhimento / medida institucional
  nonRealisationHarm : Bool    -- n.º 4 exception
  attendingDoctorInvolved : Bool -- n.º 5
  deriving Repr, DecidableEq

/-- Source: Lei 21/2014 [corpo] art. 7 n.º 1 a) (vigor 1900-01-01). Consent: from 16, minor and representative;
below 16, the representative alone. -/
def consentOK (c : MinorCase) : Bool :=
  if c.age ≥ 16 then c.minorConsent && c.repConsent else c.repConsent

/-- Source: Lei 21/2014 [corpo] art. 7 n.º 1 (vigor 1900-01-01). The cumulative conditions a)-c). -/
def n1Conditions (c : MinorCase) : Bool :=
  consentOK c && c.adequatelyInformed && c.refusalRespected

/-- Source: Lei 21/2014 [corpo] art. 7 n.º 2 (vigor 1900-01-01). Extra cumulative conditions for interventional
studies (b) read with "sendo essencial" on the second branch). -/
def n2Conditions (c : MinorCase) : Bool :=
  n1Conditions c
  && (c.directRelation || (c.onlyInMinors && c.groupBenefit && c.essentialForValidation))
  && c.preventiveDesign && c.riskThresholdFixed

/-- Source: Lei 21/2014 [corpo] art. 7 n.º 3 (vigor 1900-01-01). Non-interventional study: n.º 1 or a CEC
dispensation. Source: Lei 21/2014 [corpo] art. 7 n.º 4 (vigor 1900-01-01). Interventional study on a minor under a
care measure only if non-realisation would harm him. Source: Lei 21/2014 [corpo] art. 7 n.º 5 (vigor 1900-01-01).
In that case consent is given with the attending doctor. -/
def minorStudyAllowed (c : MinorCase) : Bool :=
  if c.interventional then
    n2Conditions c && (!c.inCareMeasure || (c.nonRealisationHarm && c.attendingDoctorInvolved))
  else
    c.cecDispensation || n1Conditions c

/-- Every interventional study on a minor needs the representative's consent: the CEC dispensation never reaches it. -/
theorem interventional_needs_rep_consent (c : MinorCase) :
    c.interventional = true → minorStudyAllowed c = true → c.repConsent = true := by
  intro hi h
  simp only [minorStudyAllowed, hi, n2Conditions, n1Conditions, consentOK, if_true,
    Bool.and_eq_true] at h
  obtain ⟨⟨⟨⟨⟨⟨hc, _⟩, _⟩, _⟩, _⟩, _⟩, _⟩ := h
  split at hc
  · simp_all
  · exact hc

/-- From 16, the minor's own consent is required for an interventional study. -/
theorem interventional_16_needs_minor_consent (c : MinorCase) :
    c.interventional = true → c.age ≥ 16 → minorStudyAllowed c = true → c.minorConsent = true := by
  intro hi ha h
  simp only [minorStudyAllowed, hi, n2Conditions, n1Conditions, consentOK, ha, if_true,
    Bool.and_eq_true] at h
  exact h.1.1.1.1.1.1.1

/-- Below 16 the minor's consent is legally irrelevant (only his refusal counts, via n.º 1 c)). -/
theorem under16_minor_consent_irrelevant (c : MinorCase) (h : c.age < 16) :
    minorStudyAllowed { c with minorConsent := true } = minorStudyAllowed { c with minorConsent := false } := by
  have : ¬ c.age ≥ 16 := by omega
  simp [minorStudyAllowed, n2Conditions, n1Conditions, consentOK, this]

/-- The dispensation of n.º 3 saves a non-interventional study but not the same study made interventional. -/
theorem dispensation_not_for_interventional :
    ∃ c : MinorCase, c.cecDispensation = true ∧ minorStudyAllowed c = true ∧
      minorStudyAllowed { c with interventional := true } = false :=
  ⟨⟨10, false, false, false, false, false, true, true, false, false, false, true, true, false, false, false⟩,
    rfl, rfl, rfl⟩

/-! ## Article 12 — financial contract -/

/-- Source: Lei 21/2014 [corpo] art. 12 n.º 1 b) (vigor 1900-01-01) and art. 52. Last day for the
centre's decision on the financial contract: 15 days from the request of the investigator or
sponsor. -/
def contractDecisionDeadline (C : Cal) (requestDay : Nat) : Nat := cpaEnd C false requestDay 15

/-- Source: Lei 21/2014 [corpo] art. 12 n.º 3 (vigor 1900-01-01). Day from which the financial contract produces
effects: the notification of the favourable CEC opinion, provided the protocol in the contract was not changed
(`none` = no effects). Source: Lei 21/2014 [corpo] art. 12 n.º 2 (vigor 1900-01-01). Approval may precede the
opinion, so the approval day plays no role in the start of effects. -/
def contractEffectsFrom (_approvalDay : Nat) (favourableNotified : Option Nat) (protocolChanged : Bool) :
    Option Nat :=
  if protocolChanged then none else favourableNotified

theorem contract_effects_independent_of_approval (a b : Nat) (f : Option Nat) (p : Bool) :
    contractEffectsFrom a f p = contractEffectsFrom b f p := rfl

/-! ## Articles 16 and 17 — CEC opinion -/

inductive StudyKind
  | clinicalTrial          -- ensaio clínico (medicines)
  | deviceInterventional   -- estudo com intervenção de dispositivos médicos
  | cosmeticInterventional -- estudo com intervenção de produtos cosméticos e de higiene corporal
  | otherInterventional
  | nonInterventional
  deriving Repr, DecidableEq

inductive Committee
  | CEIC
  | CESdesignatedByCEIC
  | CESofCentre
  deriving Repr, DecidableEq

/-- Source: Lei 21/2014 [corpo] art. 16 n.º 2 (vigor 1900-01-01). Trials and interventional device studies: the
CEIC, unless it designates a CES. Source: Lei 21/2014 [corpo] art. 16 n.º 3 (vigor 1900-01-01). Other studies: the
CES of the centre, or failing one the CEIC or a CES it designates. -/
def competentCEC (k : StudyKind) (centreHasCES ceicDesignates : Bool) : Committee :=
  match k with
  | .clinicalTrial | .deviceInterventional =>
      if ceicDesignates then .CESdesignatedByCEIC else .CEIC
  | _ =>
      if centreHasCES then .CESofCentre
      else if ceicDesignates then .CESdesignatedByCEIC else .CEIC

/-- A centre's own CES is never the CEC of a trial or interventional device study. -/
theorem trial_never_centre_CES (k : StudyKind) (hk : k = .clinicalTrial ∨ k = .deviceInterventional)
    (a b : Bool) : competentCEC k a b ≠ .CESofCentre := by
  rcases hk with rfl | rfl <;> cases b <;> simp [competentCEC]

inductive MedicineType
  | ordinary
  | geneTherapy
  | somaticCellTherapy
  | containsGMO
  | xenogenicCellTherapy
  deriving Repr, DecidableEq

/-- Gene therapy, somatic cell therapy and GMO medicines (art. 17 n.º 2 a)-c), art. 27 n.º 2 a)-c)). -/
def extensible : MedicineType → Bool
  | .geneTherapy | .somaticCellTherapy | .containsGMO => true
  | _ => false

/-- A single suspension: (request day, receipt day). -/
abbrev Suspension := Option (Nat × Nat)

/-- Two suspensions in chronological order. -/
def porOrdem (info objection : Suspension) : List (Nat × Nat) :=
  match info, objection with
  | some i, some o => if i.1 ≤ o.1 then [i, o] else [o, i]
  | i, o => i.toList ++ o.toList

/-- Source: Lei 21/2014 [corpo] art. 16 n.º 1 (vigor 1900-01-01) and art. 52. 30 days for the CEC
opinion. Source: Lei 21/2014 [corpo] art. 17 n.º 1 (vigor 1900-01-01). One suspension until the
complementary information is received. Source: Lei 21/2014 [corpo] art. 17 n.º 2 (vigor 1900-01-01).
+20 days for gene / somatic cell / GMO trials. Source: Lei 21/2014 [corpo] art. 17 n.º 3 (vigor
1900-01-01). +50 days more on consultation of experts. Source: Lei 21/2014 [corpo] art. 17 n.º 4
(vigor 1900-01-01). Xenogenic cell therapy: no period (`none`). -/
def cecOpinionDeadline (C : Cal) (submitted : Nat) (m : MedicineType) (s : Suspension)
    (extend20 experts : Bool) : Option Nat :=
  if m = .xenogenicCellTherapy then none
  else
    let ext := if extensible m && extend20 then 20 + (if experts then 50 else 0) else 0
    some (fimSuspenso C submitted (30 + ext) s.toList)

theorem cpaEnd_mono_dias (C : Cal) (d : Nat) {j k : Nat} (h : j ≤ k) :
    cpaEnd C false d j ≤ cpaEnd C false d k := by
  simp only [cpaEnd, Bool.false_eq_true, ↓reduceIte]
  exact roll_mono _ (addC_mono_k _ _ h)

/-- Without suspension, the CEC opinion is due at most 100 counted days after submission. -/
theorem cec_opinion_at_most_100 (C : Cal) (d : Nat) (m : MedicineType) (e x : Bool) (r : Nat) :
    cecOpinionDeadline C d m none e x = some r → r ≤ cpaEnd C false d 100 := by
  unfold cecOpinionDeadline
  split
  · simp
  · intro h
    simp only [Option.some.injEq, Option.toList_none, fimSuspenso] at h
    subst h
    apply cpaEnd_mono_dias
    split <;> (try split) <;> omega

/-- Ordinary medicines get no extension even if the CEC consults experts. -/
theorem ordinary_no_extension (C : Cal) (d : Nat) (e x : Bool) :
    cecOpinionDeadline C d .ordinary none e x = some (cpaEnd C false d 30) := by
  simp [cecOpinionDeadline, extensible, fimSuspenso]

/-- Source: Lei 21/2014 [corpo] art. 16 n.º 9 (vigor 1900-01-01) and art. 52. The CNPD pronounces
within 30 days. -/
def cnpdDeadline (C : Cal) (requestDay : Nat) : Nat := cpaEnd C false requestDay 30

/-! ## Article 18 — protocol amendments -/

structure Amendment where
  altersAssessedConditions : Bool  -- conditions assessed under art. 5 n.º 1
  safetyImpact : Bool              -- n.º 1 a)
  changesInterpretation : Bool     -- n.º 1 b)
  deriving Repr, DecidableEq

/-- Source: Lei 21/2014 [corpo] art. 18 n.º 1 (vigor 1900-01-01). Modifications free of a CEC opinion: those that do
not alter the assessed conditions, outside the excepted cases. Source: Lei 21/2014 [corpo] art. 18 n.º 2
(vigor 1900-01-01). The excepted cases need a CEC opinion through the RNEC. -/
def needsCECOpinion (a : Amendment) : Bool :=
  a.altersAssessedConditions || a.safetyImpact || a.changesInterpretation

/-- Source: Lei 21/2014 [corpo] art. 18 n.º 3 (vigor 1900-01-01) and art. 52. 20 days from the
request, suspended once under art. 17 n.º 1 (which names art. 18 n.º 3). -/
def amendmentOpinionDeadline (C : Cal) (requestDay : Nat) (s : Suspension) : Nat :=
  fimSuspenso C requestDay 20 s.toList

/-- Studies where INFARMED is involved: trials, interventional device and cosmetic studies. -/
def infarmedRegulated : StudyKind → Bool
  | .clinicalTrial | .deviceInterventional | .cosmeticInterventional => true
  | _ => false

inductive AmendmentOutcome
  | proceedAmended
  | proceedOriginal   -- modification withdrawn
  | halted
  deriving Repr, DecidableEq

/-- Source: Lei 21/2014 [corpo] art. 18 n.º 5 (vigor 1900-01-01). Favourable CEC opinion and no reasoned objection:
proceed with the amended protocol. Source: Lei 21/2014 [corpo] art. 18 n.º 6 (vigor 1900-01-01). With objections:
only by adapting the protocol to them, or withdrawing the modification. Source: Lei 21/2014 [corpo] art. 18 n.º 4
(vigor 1900-01-01). INFARMED must have been notified of the proposed changes in regulated studies. -/
def amendmentOutcome (k : StudyKind) (cecFavourable infarmedNotified objections adapted withdrawn : Bool) :
    AmendmentOutcome :=
  if withdrawn then .proceedOriginal
  else if !cecFavourable then .halted
  else if !infarmedRegulated k then .proceedAmended
  else if !infarmedNotified then .halted
  else if !objections || adapted then .proceedAmended
  else .halted

/-- In a non-regulated study, INFARMED objections play no role. -/
theorem nonregulated_ignores_objections (n o a : Bool) :
    amendmentOutcome .otherInterventional true n o a false = .proceedAmended := by
  simp [amendmentOutcome, infarmedRegulated]

/-! ## Article 19 — end of study -/

/-- Source: Lei 21/2014 [corpo] art. 19 n.º 1 and art. 52 (vigor 2015-08-03). 90 days from the end
of the last participant's participation. Source: Lei 21/2014 [corpo] art. 19 n.º 6 b) (vigor
2015-08-03). 15 days if a trial, device or cosmetic interventional study ended early. -/
def endNotificationDeadline (C : Cal) (k : StudyKind) (lastParticipantEnd : Nat) (early : Bool) :
    Nat :=
  cpaEnd C false lastParticipantEnd (if infarmedRegulated k && early then 15 else 90)

/-- Early termination shortens the period only in INFARMED-regulated studies. -/
theorem early_end_other_still_90 (C : Cal) (d : Nat) :
    endNotificationDeadline C .nonInterventional d true = cpaEnd C false d 90 := by
  simp [endNotificationDeadline, infarmedRegulated]

/-- Source: Lei 21/2014 [corpo] art. 19 n.º 3 and art. 52 (vigor 2015-08-03). Final report, design,
instruments and metadata: 12 months after the end of the last participant's participation. -/
def finalReportDeadline (C : Cal) (lastParticipantEnd : Date) : Nat :=
  roll C.opn (addMonths lastParticipantEnd 12).toDays

/-- Source: Lei 21/2014 [corpo] art. 19 n.º 4 and art. 52 (vigor 2015-08-03). Publications and
presentations: 30 days after divulgation. -/
def publicationDeadline (C : Cal) (divulgation : Nat) : Nat := cpaEnd C false divulgation 30

/-- Source: Lei 21/2014 [corpo] art. 19 n.º 5 and art. 52 (vigor 2015-08-03). Publicly funded
studies: public database version within three years after the end of the last participant's
participation (`none` = no obligation). -/
def publicDatabaseDeadline (C : Cal) (publiclyFunded : Bool) (lastParticipantEnd : Date) :
    Option Nat :=
  if publiclyFunded then some (roll C.opn (addMonths lastParticipantEnd 36).toDays) else none

/-- Source: Lei 21/2014 [corpo] art. 19 n.º 7 and art. 52 (vigor 2015-08-03). INFARMED transmits an
early termination for safety reasons within 15 days, for trials and interventional device studies
only. -/
def infarmedSafetyTransmissionDeadline (C : Cal) (k : StudyKind) (earlyForSafety : Bool)
    (notified : Nat) : Option Nat :=
  match k with
  | .clinicalTrial | .deviceInterventional =>
    if earlyForSafety then some (cpaEnd C false notified 15) else none
  | _ => none

/-! ## Article 21 — suspension or revocation -/

inductive Authority
  | INFARMED
  | CEC
  deriving Repr, DecidableEq

/-- Source: Lei 21/2014 [corpo] art. 21 n.º 1 (vigor 1900-01-01). INFARMED (trials, device and cosmetic studies)
or the CEC (any interventional study) may suspend or revoke, on objective reasons that the conditions ceased or on
information raising safety / scientific doubts. -/
def maySuspend (who : Authority) (k : StudyKind) (conditionsCeased safetyDoubts : Bool) : Bool :=
  (conditionsCeased || safetyDoubts) &&
    match who with
    | .INFARMED => infarmedRegulated k
    | .CEC => k != .nonInterventional

/-- Source: Lei 21/2014 [corpo] art. 21 n.º 2 (vigor 1900-01-01) and art. 52. Earliest day of the
decision: except in urgency, after the sponsor's seven consecutive days of written hearing. -/
def earliestSuspensionDecision (C : Cal) (urgent : Bool) (hearingNotified : Nat) : Nat :=
  if urgent then hearingNotified else fimSeguidos C hearingNotified 7

/-! ## Article 22 — adverse events -/

/-- Source: Lei 21/2014 [corpo] art. 22 n.º 1 and art. 52 (vigor 2015-08-03). Investigator to
sponsor: serious adverse events within 24 hours, that is one day (DL 4/2015 [anexo] art. 87 e)), of
any kind, unless the protocol or brochure exempts them from immediate notification. -/
def saeNotificationDeadline (exemptByProtocol : Bool) (knowledgeDay : Nat) : Option Nat :=
  if exemptByProtocol then none else some (knowledgeDay + 1)

/-- Source: Lei 21/2014 [corpo] art. 22 n.º 2 and art. 52 n.º 2 (vigor 2015-08-03). Detailed written
report within five days of the notification. -/
def saeReportDeadline (notificationDay : Nat) : Nat := notificationDay + 5

inductive SponsorReport
  | fatalSUSARMedicine      -- n.º 5 a)
  | seriousDeviceEvent      -- n.º 5 b)
  | otherNotifiable         -- n.º 5 c)
  | otherSUSAR              -- n.º 9
  deriving Repr, DecidableEq

/-- Source: Lei 21/2014 [corpo] art. 22 n.º 5 and art. 52 n.º 2 (vigor 2015-08-03). Sponsor
deadlines from knowledge: 7 days (medicines, fatal SUSARs), 2 days (serious device events), 7 days
(other notifiable events). Source: Lei 21/2014 [corpo] art. 22 n.º 9 (vigor 2015-08-03). Other
SUSARs: 15 days. -/
def sponsorDeadline (C : Cal) (r : SponsorReport) (knowledge : Nat) : Nat :=
  fimSeguidos C knowledge <| match r with
    | .fatalSUSARMedicine => 7
    | .seriousDeviceEvent => 2
    | .otherNotifiable => 7
    | .otherSUSAR => 15

/-- Source: Lei 21/2014 [corpo] art. 22 n.º 6 and art. 52 n.º 2 (vigor 2015-08-03). Relevant
follow-up information on n.º 5 a) reports: eight days counted from the end of the seven-day
period. -/
def fatalFollowupDeadline (C : Cal) (knowledge : Nat) : Nat :=
  fimSeguidos C (sponsorDeadline C .fatalSUSARMedicine knowledge) 8

theorem fatal_followup_not_before_other_susar (C : Cal) (k : Nat) :
    sponsorDeadline C .otherSUSAR k ≤ fatalFollowupDeadline C k := by
  have h := roll_ge C.opn (k + 7)
  simp only [fatalFollowupDeadline, sponsorDeadline, fimSeguidos]
  exact roll_mono _ (by omega)

/-- The two end together when the service is open on the seventh day. -/
theorem fatal_followup_equals_other_susar (C : Cal) (k : Nat) (h : C.opn (k + 7) = true) :
    fatalFollowupDeadline C k = sponsorDeadline C .otherSUSAR k := by
  simp only [fatalFollowupDeadline, sponsorDeadline, fimSeguidos, roll_self _ _ h]

/-- Otherwise they may not: known on Saturday 7 March 2026, the seven days end on Monday 16, the
follow-up is due on Tuesday 24 and the report on another SUSAR on Monday 23. -/
example : fatalFollowupDeadline pt (Date.toDays ⟨2026, 3, 7⟩) = Date.toDays ⟨2026, 3, 24⟩ ∧
    sponsorDeadline pt .otherSUSAR (Date.toDays ⟨2026, 3, 7⟩) = Date.toDays ⟨2026, 3, 23⟩ := by
  decide +kernel

/-- The device deadline is the shortest of the sponsor deadlines. -/
theorem device_deadline_shortest (C : Cal) (r : SponsorReport) (k : Nat) :
    sponsorDeadline C .seriousDeviceEvent k ≤ sponsorDeadline C r k := by
  cases r <;> simp only [sponsorDeadline, fimSeguidos] <;> exact roll_mono _ (by omega)

/-! ## Articles 26 and 27 — authorisation of clinical trials -/

/-- Source: Lei 21/2014 [corpo] art. 26 n.º 2 (vigor 1900-01-01) and art. 52. INFARMED decides
within 30 days. Source: Lei 21/2014 [corpo] art. 26 n.º 3 (vigor 1900-01-01). One suspension for
complementary information. Source: Lei 21/2014 [corpo] art. 26 n.º 4 (vigor 1900-01-01). One
suspension from objections to the modification. Source: Lei 21/2014 [corpo] art. 27 n.º 3 (vigor
1900-01-01). +20 days for gene / somatic cell / GMO medicines. Source: Lei 21/2014 [corpo] art. 27
n.º 4 (vigor 1900-01-01). +50 days more on consultation of experts. Source: Lei 21/2014 [corpo] art.
27 n.º 5 (vigor 1900-01-01). Xenogenic cell therapy: no period. -/
def trialAuthDeadline (C : Cal) (submitted : Nat) (m : MedicineType) (info objection : Suspension)
    (extend20 experts : Bool) : Option Nat :=
  if m = .xenogenicCellTherapy then none
  else
    let ext := if extensible m && extend20 then 20 + (if experts then 50 else 0) else 0
    some (fimSuspenso C submitted (30 + ext) (porOrdem info objection))

/-- INFARMED's authorisation period and the CEC opinion period run in parallel with identical length when there is
no objection suspension. -/
theorem auth_and_opinion_same_length (C : Cal) (d : Nat) (m : MedicineType) (s : Suspension)
    (e x : Bool) : trialAuthDeadline C d m s none e x = cecOpinionDeadline C d m s e x := by
  cases s <;> simp [trialAuthDeadline, cecOpinionDeadline, porOrdem]

inductive AuthDecision
  | rejected
  | pending
  deriving Repr, DecidableEq

/-- Source: Lei 21/2014 [corpo] art. 26 n.º 5 (vigor 1900-01-01). After reasoned objections, failure to modify the
application in the period set means rejection. Source: Lei 21/2014 [corpo] art. 33 n.º 8 (vigor 1900-01-01). Same
rule for interventional device studies. -/
def afterObjections (modifiedInTime : Bool) : AuthDecision :=
  if modifiedInTime then .pending else .rejected

/-- Source: Lei 21/2014 [corpo] art. 27 n.º 2 (vigor 1900-01-01). Express authorisation always required for gene,
somatic cell, GMO and xenogenic cell therapy. Source: Lei 21/2014 [corpo] art. 27 n.º 1 (vigor 1900-01-01).
INFARMED may require it for medicines without MA in annex A of Reg. 726/2004 or with special biological
characteristics. -/
def expressAuthRequired (m : MedicineType) (infarmedRequires : Bool) : Bool :=
  m != .ordinary || infarmedRequires

/-- Source: Lei 21/2014 [corpo] art. 27 n.º 6 (vigor 1900-01-01). No trial with gene therapy that may modify the
participant's germ-line genetic identity. -/
def germlineBanBlocks (m : MedicineType) (mayModifyGermline : Bool) : Bool :=
  m = .geneTherapy && mayModifyGermline

/-! ## Article 30 — qualified pharmacist -/

/-- Source: Lei 21/2014 [corpo] art. 30 n.º 2 (vigor 1900-01-01). The register is kept available for 10 years. -/
def registerRetentionUntil (from_ : Date) : Date := addMonths from_ 120

/-- Source: Lei 21/2014 [corpo] art. 30 n.º 3 (vigor 1900-01-01). Investigational medicines from another EU member
State escape further control when n.º 1 a), b) or c) is met and batch-release certificates signed by the qualified
pharmacist accompany them. -/
def euImportFreeOfControl (n1abcMet certificates : Bool) : Bool := n1abcMet && certificates

/-! ## Article 33 — medical devices -/

inductive DeviceClass
  | I | IIa | IIb | III
  deriving Repr, DecidableEq

/-- Source: Lei 21/2014 [corpo] art. 33 n.º 2 (vigor 1900-01-01). INFARMED authorisation for class III, implantable,
and long-term invasive IIa/IIb devices. Source: Lei 21/2014 [corpo] art. 33 n.º 3 (vigor 1900-01-01). Otherwise
only a favourable CEC opinion and notification of INFARMED (`false`). -/
def deviceNeedsAuthorisation (c : DeviceClass) (implantable invasiveLongTerm : Bool) : Bool :=
  c = .III || implantable || ((c = .IIa || c = .IIb) && invasiveLongTerm)

/-- A non-implantable class I device never needs authorisation, even if invasive and long-term. -/
theorem classI_never_authorised (inv : Bool) : deviceNeedsAuthorisation .I false inv = false := by
  cases inv <;> rfl

/-- Source: Lei 21/2014 [corpo] art. 33 n.º 5 (vigor 1900-01-01) and art. 52. INFARMED decides
within 30 days. Source: Lei 21/2014 [corpo] art. 33 n.º 6 (vigor 1900-01-01). One suspension for
complementary information. Source: Lei 21/2014 [corpo] art. 33 n.º 7 (vigor 1900-01-01). One
suspension pending the modification after objections. -/
def deviceAuthDeadline (C : Cal) (submitted : Nat) (info objection : Suspension) : Nat :=
  fimSuspenso C submitted 30 (porOrdem info objection)

theorem device_same_as_ordinary_trial (C : Cal) (d : Nat) (i o : Suspension) (e x : Bool) :
    trialAuthDeadline C d .ordinary i o e x = some (deviceAuthDeadline C d i o) := by
  simp [trialAuthDeadline, deviceAuthDeadline, extensible]

/-! ## Article 34 — cosmetics -/

/-- Source: Lei 21/2014 [corpo] art. 34 n.º 1 (vigor 1900-01-01). Prior notification to INFARMED by the sponsor.
Source: Lei 21/2014 [corpo] art. 34 n.º 3 (vigor 1900-01-01) and art. 52. The study may start 30
days after the notification, unless INFARMED notifies a reasoned unfavourable decision within that
period. -/
def cosmeticMayStart (C : Cal) (notified : Nat) (unfavourableNotified : Option Nat) (day : Nat) :
    Bool :=
  decide (cpaEnd C false notified 30 ≤ day) &&
    match unfavourableNotified with
    | some u => decide (cpaEnd C false notified 30 < u)
    | none => true

/-- A decision notified after the 30 days does not block the start under art. 34 (only art. 21 can then act). -/
theorem late_unfavourable_does_not_block (C : Cal) (n u day : Nat)
    (hu : cpaEnd C false n 30 < u) (hd : cpaEnd C false n 30 ≤ day) :
    cosmeticMayStart C n (some u) day = true := by
  simp [cosmeticMayStart, hu, hd]

/-! ## Article 39 — RNEC -/

/-- Source: Lei 21/2014 [corpo] art. 39 n.º 6 (vigor 2015-08-03). Trials and interventional device studies are
registered in the RNEC before or at the same time as the opinion or authorisation request. -/
def registrationTimely (k : StudyKind) (registered request : Nat) : Bool :=
  match k with
  | .clinicalTrial | .deviceInterventional => registered ≤ request
  | _ => true

/-- Source: Lei 21/2014 [corpo] art. 39 n.º 7 and art. 52 (vigor 2015-08-03). Publications,
presentations and reports placed in the RNEC within 30 days after divulgation. -/
def rnecPublicationDeadline (C : Cal) (divulgation : Nat) : Nat := cpaEnd C false divulgation 30

theorem rnec_publication_matches_art19 (C : Cal) (d : Nat) :
    rnecPublicationDeadline C d = publicationDeadline C d := rfl

/-- Source: Lei 21/2014 [corpo] art. 39 n.º 3 m) and art. 52 (vigor 2015-08-03). Publicly funded
studies: public database within three years after the conclusion of the registered study. -/
def rnecPublicDatabaseDeadline (C : Cal) (publiclyFunded : Bool) (studyConclusion : Date) :
    Option Nat :=
  if publiclyFunded then some (roll C.opn (addMonths studyConclusion 36).toDays) else none

/-! ## Article 45 — contraordenações -/

inductive Offender
  | natural
  | legal
  deriving Repr, DecidableEq

/-- Source: Lei 21/2014 [corpo] art. 45 n.º 1 (vigor 1900-01-01). Coima frame (min, max) in cents for any of the
offences a)-k): natural persons 500 € to 50 000 €, legal persons 5 000 € to 750 000 €. -/
def coimaFrame : Offender → Cents × Cents
  | .natural => (50000, 5000000)
  | .legal => (500000, 75000000)

/-- Source: Lei 21/2014 [corpo] art. 45 n.º 2 (vigor 1900-01-01). Attempt and negligence are punishable: the
offence is punishable whatever the mode (no reduction is stated here). -/
def punishable (_attempt _negligent : Bool) : Bool := true

def coimaWithinFrame (o : Offender) (x : Cents) : Prop := (coimaFrame o).1 ≤ x ∧ x ≤ (coimaFrame o).2

/-- The frames overlap: any amount from 5 000 € to 50 000 € fits both. -/
theorem frames_overlap (x : Cents) (h1 : 500000 ≤ x) (h2 : x ≤ 5000000) :
    coimaWithinFrame .natural x ∧ coimaWithinFrame .legal x := by
  simp only [coimaWithinFrame, coimaFrame]; unfold Cents at *; omega

/-! ## Article 47 — destination of the coimas -/

/-- Shares (milli-percent) of the State, the competent authority and the IGAS. -/
structure Split where
  state : Rate
  authority : Rate
  igas : Rate
  deriving Repr, DecidableEq

/-- Source: Lei 21/2014 [corpo] art. 47 n.º 1 (vigor 1900-01-01). 60 % State, 30 % competent authority, 10 % IGAS
when it intervenes. Source: Lei 21/2014 [corpo] art. 47 n.º 2 (vigor 1900-01-01). Otherwise the 10 % goes to the
competent authority. -/
def coimaSplit (igasIntervenes : Bool) : Split :=
  if igasIntervenes then ⟨60000, 30000, 10000⟩ else ⟨60000, 40000, 0⟩

theorem split_total (b : Bool) : (coimaSplit b).state + (coimaSplit b).authority + (coimaSplit b).igas = 100000 := by
  cases b <;> decide

/-! ## Articles 55 and 56 — entry into force and regulation -/

/-- Publication date of Lei 21/2014 (DR n.º 75/2014, Série I, as shown in the DB header). -/
def publication : Date := ⟨2014, 4, 16⟩

/-- Source: Lei 21/2014 [corpo] art. 56 (vigor 1900-01-01). Entry into force 60 days after publication (counted
continuously from the publication day). -/
def entryIntoForce : Date := publication.addDays 60

/-- Source: Lei 21/2014 [corpo] art. 55 (vigor 1900-01-01) and art. 52. The regulation is approved
within 120 days from entry into force. -/
def regulationDeadline (C : Cal) : Nat := cpaEnd C false entryIntoForce.toDays 120

example : entryIntoForce = ⟨2014, 6, 15⟩ := by decide +kernel

/-- Source: Lei 23/2012 [corpo] art. 10 n.º 1 (vigor 2013-10-01). The holidays of 2014: Corpo de
Deus and 1 December did not count from 2013. The other two dates that the law removed, 5 October
and 1 November, fell on a weekend in 2014. -/
def calendario2014 : Cal :=
  { pt with
    hol := fun z => pt.hol z && z != Date.toDays ⟨2014, 6, 19⟩ && z != Date.toDays ⟨2014, 12, 1⟩ }

/-- The regulation is due by 1 December 2014 with the holidays of that year; with the present ones,
of `pt`, the end would be 3 December. -/
theorem regulation_due_1_december :
    regulationDeadline calendario2014 = Date.toDays ⟨2014, 12, 1⟩ ∧
      regulationDeadline pt = Date.toDays ⟨2014, 12, 3⟩ := by
  decide +kernel

end Law.Acts.Lei_21_2014.P007
