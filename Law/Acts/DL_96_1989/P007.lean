import Law.Common
import Law.Prazos.Counting

/-!
# DL 96/1989 (Registo Internacional de Navios da Madeira, MAR), selected articles

## Articles formalized
* 4: technical commission (three members), technical group of 2 to 5 specialists, increase under n.º 8 e),
  one-year renewable commission, eligibility (licenciatura + competence), pay at TRU level 50.
* 14-B: channels of presentation, order of annotation (in-person by order of delivery, mail on the day of
  reception right after the last in-person presentation), urgent registration requested ≥ 48 hours ahead.
* 14-D: documents delivered at a consular post: remittance within 15 days, notification up to presentation.
* 14-E: registration within one working day in annotation order; urgent ones within one hour.
* 14-F: certificate valid six months, renewable by equal periods while current; one free electronic certificate
  per process for three months.
* 14-J: enforcement of a ship mortgage: 30 days' notice, transfer only after valuation and maturity, restitution
  of the surplus.
* 15-A: provisional registration: 90 days, extension of 60 on request (justo impedimento), ex officio up to 60.
* 20: crew nationality quota (at least 30 %), ministerial exception, recreational craft excluded.
* 25: compulsory social protection, regime geral for nationals/residents, contribution rate 2,7 % (2,0 + 0,7).
* 28: coima up to EUR 1 000 / EUR 15 000 (natural / legal person), accessory sanctions, negligence.

## Modelling choices and readings
* Times: days are day numbers (as in `Law.Prazos`), hours are hour numbers, months are month numbers.
  "Dia útil" (14-E n.º 1) uses `Law.Prazos.addC` over a working-day calendar given as a parameter.
* Judgment facts ("devidamente justificados", "justo impedimento", "quando tal se justifique", competence
  of the specialists) are `Bool` inputs. The TRU amount of level 50 is a parameter.
* 4 n.º 8 e) lets the group be enlarged "aplicando-se o disposto nos n.os 5 a 7"; n.º 5 contains the cap
  "máximo de cinco". Read literally (cap kept) the enlargement is void (`literal_cap_voids_increase`); the
  evident reading applies only designation, commission and pay. `groupSizeOk` carries both readings. Note,
  not a finding: e) is the special rule and plainly overrides the cap.
* 14-B n.º 4: mail goes after every in-person presentation of the day of reception, whatever the hour of
  arrival (`mail_after_inperson`). Electronic presentation is left to the portaria (n.º 2); it is not ranked.
* 14-J n.º 4: "a diferença entre o valor apurado ... e o montante da obrigação garantida, depois de
  satisfeitos os créditos ... privilegiados" is read (A) as the residue after the other claims, or (B) as
  value minus secured debt, the "depois" being only about timing. `restitution_readings_differ` gives the
  exact cases; under (B) the distribution can exceed the ship's value (`readingB_overdistributes`). Note.
* 15-A: whether the requested extension (n.º 3) and the ex officio one (n.º 4) cumulate is not said: flag
  `cumulate` (maximum 210 vs 150 days, `max_lapse`).
* 20 n.º 1: "pelo menos 30 %" is checked exactly in integers (100 * qualified ≥ 30 * crew).
* 25 n.º 3: rates in milli-percent; amounts floor to the cent; the two shares may fall one cent short of the
  total (`shares_vs_total`).
* 28: the "até" frame has no minimum in the text; the minimum is left to the general regime (not encoded).

## Notes (not findings)
* 28 n.º 1 lists "do artigo 25.º" as a whole, including n.º 4, which is only a permission (voluntary insurance),
  and "n.º 3 do artigo 15.º", which grants cabotage access; their "violation" can only mean acting outside the
  conditions they set. Harmless.
* 4 n.º 1 b) "Região Antónoma" (typo in the DB text).

## Findings
None.

## Left out
Composition details and competences of the commission (4 n.º 1-4, 8 a)-d), 9, 10), the portaria on electronic
presentation (14-B n.º 2, 14-F n.º 2), evidential value of electronic certificates (14-F n.º 3), the ranking of
creditors (14-J n.º 3, remission to the concurso de créditos), accounting duty (14-J n.º 5), the processing
authority (28 n.º 4).
-/

namespace Law.Acts.DL_96_1989.P007

open Law

/-! ## Article 4 -/

/-- Source: DL 96/1989 [corpo] art. 4 n.º 1 (vigor 2022-01-19). Members of the technical commission. -/
inductive CommissionMember
  | governmentRep   -- a) chairs
  | madeiraRep      -- b)
  | inspectionRep   -- c)
  deriving DecidableEq, Repr

/-- Source: DL 96/1989 [corpo] art. 4 n.º 1 a) (vigor 2022-01-19). The government representative chairs. -/
def chairs : CommissionMember → Bool
  | .governmentRep => true
  | _ => false

/-- Source: DL 96/1989 [corpo] art. 4 n.º 5 e n.º 8 e) (vigor 2022-01-19). Size of the technical group:
2 to 5 specialists; after an increase under n.º 8 e) (justified, on DGRM proposal) the cap of 5 is lifted
(`literal = false`) or kept, as a literal reading of "aplicando-se o disposto nos n.os 5 a 7" gives
(`literal = true`). -/
def groupSizeOk (literal increased : Bool) (n : Nat) : Bool :=
  if increased && !literal then 2 ≤ n else 2 ≤ n && n ≤ 5

/-- Source: DL 96/1989 [corpo] art. 4 n.º 8 e) (vigor 2022-01-19). An increase may be made only in duly
justified situations, on proposal of the DGRM in articulation with the commission. -/
def increaseAllowed (justified dgrmProposal commissionArticulation : Bool) : Bool :=
  justified && dgrmProposal && commissionArticulation

/-- Read literally, n.º 8 e) adds nothing: the admissible sizes are those of n.º 5. -/
theorem literal_cap_voids_increase (n : Nat) :
    groupSizeOk true true n = groupSizeOk true false n := by
  simp [groupSizeOk]

/-- Under the evident reading an increase admits six or more specialists. -/
theorem increase_exceeds_cap : groupSizeOk false true 6 = true ∧ groupSizeOk false false 6 = false := by
  decide

/-- Source: DL 96/1989 [corpo] art. 4 n.º 6 (vigor 2022-01-19). Eligibility of a specialist: licenciado with
technical competence, aptitude, professional experience and adequate training (the public-sector link is only
a preference, not a condition). -/
def specialistEligible (licenciado competence aptitude experience training : Bool) : Bool :=
  licenciado && competence && aptitude && experience && training

/-- Source: DL 96/1989 [corpo] art. 4 n.º 6 (vigor 2022-01-19). Commission of service of one year, renewable:
the commission started at month `start` and renewed `k` times is in force at month `t`. -/
def specialistInOffice (start k t : Nat) : Bool :=
  start ≤ t && t < start + 12 * (k + 1)

/-- Source: DL 96/1989 [corpo] art. 4 n.º 7 (vigor 2022-01-19). Specialists are paid at level 50 of the
tabela remuneratória única (`tru` gives the amount of each level). -/
def specialistPay (tru : Nat → Cents) : Cents := tru 50

/-! ## Article 14-B: presentation and annotation -/

/-- Source: DL 96/1989 [corpo] art. 14-B n.º 1 (vigor 2020-09-01). Channels of presentation. -/
inductive Channel
  | inPerson
  | electronic
  | mail
  deriving DecidableEq, Repr

/-- A presentation: day of delivery/reception, channel, and the sequence number of delivery that day. -/
structure Presentation where
  day : Nat
  channel : Channel
  seq : Nat
  deriving Repr

/-- Source: DL 96/1989 [corpo] art. 14-B n.º 3 e 4 (vigor 2020-09-01). Annotation key, ordered
lexicographically: in-person presentations by order of delivery; mail on the day of reception, immediately
after the last in-person presentation. Electronic presentation is ranked by the portaria (n.º 2), here with
the in-person ones by sequence. -/
def annotKey (p : Presentation) : Nat × Nat × Nat :=
  (p.day, (if p.channel = .mail then 1 else 0), p.seq)

/-- Lexicographic "annotated before". -/
def annotBefore (p q : Presentation) : Prop :=
  let a := annotKey p; let b := annotKey q
  a.1 < b.1 ∨ (a.1 = b.1 ∧ (a.2.1 < b.2.1 ∨ (a.2.1 = b.2.1 ∧ a.2.2 < b.2.2)))

/-- Mail received on a day is annotated after every in-person presentation of that day, even one delivered
later in the day. -/
theorem mail_after_inperson (d s t : Nat) :
    annotBefore ⟨d, .inPerson, t⟩ ⟨d, .mail, s⟩ := by
  simp [annotBefore, annotKey]

/-- Source: DL 96/1989 [corpo] art. 14-B n.º 5 (vigor 2020-09-01). Urgent registration (outside the order of
annotation and outside office hours) is available in duly justified cases if the need is expressly indicated
at least 48 hours before the presentation (hours as hour numbers). -/
def urgentAdmissible (justified expresslyIndicated : Bool) (indicatedAt presentedAt : Nat) : Bool :=
  justified && expresslyIndicated && indicatedAt + 48 ≤ presentedAt

/-! ## Article 14-D: consular delivery -/

/-- Source: DL 96/1989 [corpo] art. 14-D n.º 1 a 2 (vigor 2020-09-01). The consular post remits the documents
to the Conservatória within 15 days of delivery and notifies it, at the latest by the moment of presentation,
that it holds them. -/
def consularCompliant (deliveredDay remittedDay notifiedDay presentedDay : Nat) : Bool :=
  remittedDay ≤ deliveredDay + 15 && notifiedDay ≤ presentedDay

/-- The presentation (and its priority) can precede the arrival of the documents at the Conservatória:
14-D n.º 4 keeps the definitive inscription available. -/
theorem presentation_before_arrival :
    ∃ dl rm nt pr, consularCompliant dl rm nt pr = true ∧ pr < rm :=
  ⟨0, 15, 1, 1, by decide⟩

/-! ## Article 14-E: time to register -/

/-- Source: DL 96/1989 [corpo] art. 14-E n.º 1 (vigor 2020-09-01). Ordinary registrations are made within one
working day of presentation (`working` is the working-day calendar on day numbers). -/
def ordinaryDeadline (working : Nat → Bool) (presentedDay : Nat) : Nat :=
  Law.Prazos.addC working presentedDay 1

/-- Source: DL 96/1989 [corpo] art. 14-E n.º 2 (vigor 2020-09-01). Urgent registrations (14-B n.º 5) are made
within one hour of presentation (hour numbers). -/
def urgentDeadline (presentedAt : Nat) : Nat := presentedAt + 1

/-- The urgent path requires at least 49 hours from the indication of need to the deadline for registration. -/
theorem urgent_lead_time (j e : Bool) (ind pres : Nat) (h : urgentAdmissible j e ind pres = true) :
    ind + 49 ≤ urgentDeadline pres := by
  simp [urgentAdmissible] at h
  simp [urgentDeadline]; omega

/-- The ordinary deadline is always after the day of presentation. -/
theorem ordinary_after_presentation (w : Nat → Bool) (d : Nat) : d < ordinaryDeadline w d :=
  Law.Prazos.addC_lt w d 0

/-! ## Article 14-F: certificates -/

/-- Source: DL 96/1989 [corpo] art. 14-F n.º 1 (vigor 2020-09-01). A certificate issued in month `issued` and
revalidated `k` times (each revalidation requires the information still current) is valid at month `t`. -/
def certificateValid (issued k t : Nat) (stillCurrent : Bool) : Bool :=
  issued ≤ t && (t < issued + 6 || (stillCurrent && t < issued + 6 * (k + 1)))

/-- Source: DL 96/1989 [corpo] art. 14-F n.º 4 (vigor 2020-09-01). One free electronic certificate per
registration process, available for three months. -/
def freeElectronicAvailable (processMonth t : Nat) : Bool :=
  processMonth ≤ t && t < processMonth + 3

/-! ## Article 14-J: enforcement of a ship mortgage -/

/-- Source: DL 96/1989 [corpo] art. 14-J n.º 1 e 2 (vigor 2020-09-01). The transfer of ownership may take place
only if the debtor was notified at least 30 days before, the ship was valued (by contract criteria or an
independent third party) and the obligation has fallen due. -/
def transferAllowed (notifiedDay transferDay maturityDay : Nat) (valued : Bool) : Bool :=
  notifiedDay + 30 ≤ transferDay && valued && maturityDay ≤ transferDay

/-- Source: DL 96/1989 [corpo] art. 14-J n.º 4 (vigor 2020-09-01). Restitution to the owner. Reading A: the
residue of the value after the secured debt and the privileged/secured claims of other creditors; reading B:
value minus secured debt, paid after those claims. Never negative. -/
def restitution (readingA : Bool) (value secured others : Cents) : Cents :=
  if readingA then max 0 (value - secured - others) else max 0 (value - secured)

/-- The readings differ exactly when there are other claims and the value exceeds the secured debt. -/
theorem restitution_readings_differ (v s o : Cents) (ho : 0 ≤ o) :
    restitution true v s o ≠ restitution false v s o ↔ (0 < o ∧ s < v) := by
  unfold restitution Cents at *
  simp only [if_true, Bool.false_eq_true, if_false]
  constructor
  · intro h
    refine ⟨?_, ?_⟩
    · apply Classical.byContradiction; intro h'
      exact h (by have : o = 0 := by omega
                  subst this; simp)
    · apply Classical.byContradiction; intro h'
      exact h (by rw [Int.max_eq_left (by omega), Int.max_eq_left (by omega)])
  · intro ⟨h1, h2⟩ h
    rw [Int.max_eq_right (by omega : (0:Int) ≤ v - s)] at h
    by_cases h3 : 0 ≤ v - s - o
    · rw [Int.max_eq_right h3] at h; omega
    · rw [Int.max_eq_left (by omega)] at h; omega

/-- Under reading B, secured debt + other claims + restitution can exceed the value of the ship. -/
theorem readingB_overdistributes :
    ∃ v s o : Cents, 0 ≤ s ∧ 0 ≤ o ∧ s ≤ v ∧ v < s + o + restitution false v s o :=
  ⟨100, 50, 10, by decide⟩

/-! ## Article 15-A: provisional registration -/

/-- Source: DL 96/1989 [corpo] art. 15-A n.º 2 a 4 (vigor 2020-09-01). Day on which a provisional registration
lapses: 90 days after it, plus 60 if the applicant asked with proof of justo impedimento (n.º 3), plus an ex
officio extension of up to 60 days when justified (n.º 4). `cumulate` says whether both extensions add up;
otherwise the longer one applies. -/
def lapseDay (cumulate : Bool) (regDay : Nat) (requested justoImpedimento : Bool)
    (officioJustified : Bool) (officioDays : Nat) : Nat :=
  let a := if requested && justoImpedimento then 60 else 0
  let b := if officioJustified then min officioDays 60 else 0
  regDay + 90 + (if cumulate then a + b else max a b)

/-- Source: DL 96/1989 [corpo] art. 15-A n.º 2 (vigor 2020-09-01). The registration becomes definitive only
if the originals and the request are delivered by the lapse day; otherwise it lapses. -/
def provisionalLapsed (lapse : Nat) (deliveredDay : Option Nat) : Bool :=
  match deliveredDay with
  | some d => lapse < d
  | none => true

/-- Maximum duration of a provisional registration: 210 days if extensions cumulate, 150 otherwise. -/
theorem max_lapse (r : Nat) (q j o : Bool) (k : Nat) :
    lapseDay true r q j o k ≤ r + 210 ∧ lapseDay false r q j o k ≤ r + 150 := by
  unfold lapseDay
  cases q <;> cases j <;> cases o <;> simp <;> omega

/-! ## Article 20: crew nationality -/

/-- Source: DL 96/1989 [corpo] art. 20 (vigor 2015-10-14). Crew rule: at least 30 % of the crew are Portuguese,
European or from Portuguese-speaking countries, unless the government member authorised other nationalities
(special case, recruitment impossible) or the craft is recreational. -/
def crewCompliant (crew qualified : Nat) (authorised recreational : Bool) : Bool :=
  recreational || authorised || 30 * crew ≤ 100 * qualified

/-- The threshold rounds up: a crew of 10 needs 3, a crew of 11 needs 4. -/
theorem crew_threshold_rounds_up :
    crewCompliant 10 3 false false = true ∧ crewCompliant 11 3 false false = false ∧
    crewCompliant 11 4 false false = true := by decide

/-! ## Article 25: social protection -/

/-- Source: DL 96/1989 [corpo] art. 25 n.º 2 (vigor 2015-03-22). Nationals or residents must be covered through
the regime geral of employed workers; others by any social protection scheme. -/
def mustUseRegimeGeral (national resident : Bool) : Bool := national || resident

/-- Source: DL 96/1989 [corpo] art. 25 n.º 3 (vigor 2015-03-22). Contribution rates (milli-percent):
total 2,7 %, employer 2,0 %, worker 0,7 %. -/
def rateTotal : Rate := 2700
/-- Source: DL 96/1989 [corpo] art. 25 n.º 3 (vigor 2015-03-22). Employer share 2,0 %. -/
def rateEmployer : Rate := 2000
/-- Source: DL 96/1989 [corpo] art. 25 n.º 3 (vigor 2015-03-22). Worker share 0,7 %. -/
def rateWorker : Rate := 700

/-- Contribution on a base, floored to the cent (rate in milli-percent). -/
def contribution (base : Cents) (r : Rate) : Cents := scaled base r / 100000

theorem rates_add_up : rateEmployer + rateWorker = rateTotal := by decide

/-- With flooring, the two shares fall short of the total by at most one cent. -/
theorem shares_vs_total (b : Cents) :
    contribution b rateEmployer + contribution b rateWorker ≤ contribution b rateTotal ∧
    contribution b rateTotal ≤ contribution b rateEmployer + contribution b rateWorker + 1 := by
  unfold contribution scaled rateEmployer rateWorker rateTotal Cents Rate at *
  omega

/-! ## Article 28: coimas -/

/-- Source: DL 96/1989 [corpo] art. 28 n.º 1 (vigor 2015-10-14). Provisions whose violation is a
contraordenação. -/
inductive Offence
  | art6 | art8n2 | art11n2 | art15n3 | art20n1 | art21n1 | art25
  deriving DecidableEq, Repr

/-- Source: DL 96/1989 [corpo] art. 28 n.º 1 e 3 (vigor 2015-10-14). Maximum coima: EUR 1 000 for a natural
person, EUR 15 000 for a legal person (in cents); negligence is also punishable (n.º 3). -/
def coimaMax (legalPerson : Bool) : Cents := if legalPerson then 1500000 else 100000

/-- Source: DL 96/1989 [corpo] art. 28 n.º 1 e 3 (vigor 2015-10-14). A coima is within the frame. -/
def coimaInFrame (legalPerson : Bool) (amount : Cents) : Bool :=
  0 < amount && amount ≤ coimaMax legalPerson

/-- Source: DL 96/1989 [corpo] art. 28 n.º 3 (vigor 2015-10-14). Liability: intent or negligence. -/
def punishable (intent negligence : Bool) : Bool := intent || negligence

/-- Source: DL 96/1989 [corpo] art. 28 n.º 2 (vigor 2015-10-14). Accessory sanction (temporary suspension or
cancellation of the registration) is available only for art. 8 n.º 2 and art. 15 n.º 3. -/
def accessoryAvailable : Offence → Bool
  | .art8n2 | .art15n3 => true
  | _ => false

/-- A breach of the crew quota (art. 20 n.º 1) or of social protection (art. 25) can never cost the registration;
only the coima applies. -/
theorem crew_and_social_no_cancellation :
    accessoryAvailable .art20n1 = false ∧ accessoryAvailable .art25 = false := by decide

/-- The cap for a legal person is fifteen times the cap for a natural person. -/
theorem coima_ratio : coimaMax true = 15 * coimaMax false := by decide

end Law.Acts.DL_96_1989.P007
