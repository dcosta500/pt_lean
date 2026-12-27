import Law.Common
import Law.Prazos.Counting

/-!
# Lei Orgânica 4/2000 (regime jurídico do referendo local), batch 013: popular initiative procedure,
# publicity, electorate, campaign rights, accounts, polling stations, mesa, polling-day operations

## Articles formalized
17 (processing of the popular initiative), 34 (publicity of the referendum), 35 (electorate), 38 (parties'
declaration), 47 (assembly and demonstration in the campaign), 48 (sound propaganda), 53 (private publications),
59 (use of leased premises), 60 (telephones), 64 (filing of accounts), 65 (review of accounts), 66 (polling
assemblies and sections), 77 (complaint against mesa designation), 82 (substitutions), 84 (quorum), 88
(delegates' immunity), 94 (distribution of ballots), 103 (secrecy), 105 (opening), 106 (impossibility of opening),
107 (irregularities), 109 (interruption), 111 (close of polling), 121 n.º 4 (mesa deliberations).

## Modelling choices and readings
* Days are day numbers (`Nat`, e.g. `Law.Date.toDays`); "no prazo de N dias a contar de X" is `X + N`, an act is
  in time if it is done on or before that day. Times of day are minutes since 00:00 of the day the event started, so
  02:00 of the following night is `26 * 60`.
* Art. 17 n.º 3 does not say from when the commission's 15 days run; they are counted from its constitution.
  Art. 65 n.º 1 does not say from when the CNE's 90 days run; they are counted from the filing of the accounts;
  n.º 2's 15 days from the CNE's notification; n.º 3's 30 days from the referral to the Tribunal de Contas.
* Art. 35: residence "há mais de dois anos" is counted from the day the legal residence began to
  the day of assessment, from date to date (DL 47344/1966 [anexo] art. 279 c)): from the day after
  the one on which the two years end. Reciprocity ("em condições de reciprocidade",
  "quando de igual direito gozem") is the Boolean `reciprocal`.
* Art. 47 n.º 7 extends the limit of DL 406/74 art. 11 (0:30, read from the DB, which does not apply in closed venues
  and the other cases it lists) to 2:00. Art. 48 n.º 2: sound propaganda is allowed from 08:00 to 23:00 inclusive and,
  "sem prejuízo" of art. 47 n.º 7, at the rallies of that article up to 02:00.
* Art. 47 n.º 8: the appeal of DL 406/74 art. 14 n.º 1 (15 days, ordinary courts, read from the DB) becomes 1 day, to the
  Tribunal Constitucional.
* Art. 53 n.º 1: the campaign starts on the 12th day before the referendum (art. 45, read from the DB), so the
  communication is due by day `R - 15`.
* Art. 66 n.º 2: "sensivelmente superior a 1000" and the adequacy of the sections are judgment (`sensiblyAbove1000`);
  the soft target "que não ultrapasse sensivelmente esse número" is encoded as the least number of sections with at
  most 1000 electors each, `⌈E / 1000⌉`, which only binds "sempre que possível".
* Art. 82 n.º 1: "mediante acordo da maioria dos delegados presentes" is a strict majority of the delegates present
  (`2 * agree > present`). With no delegate present the literal majority cannot be reached (`no_delegates_no_substitute`);
  the alternative reading treats it as vacuous. Kept as a note: the article does not say what happens then; the
  mesa is then not constituted, which is the case of art. 106 a).
* Art. 84: the mesa has 5 members (art. 72 n.º 2, read from the DB); "maioria dos membros" is at least 3 present.
* Art. 88 n.º 1: "crime punível com pena de prisão superior a três anos" (> 36 months) and "em flagrante delito" are
  cumulative.
* Art. 94 n.º 2: "número igual ao dos correspondentes eleitores, mais 10%" does not say how to round; the 10 % is
  rounded up (`ballotsRequired`). The exact count exists only when the electorate is a multiple of 10 (`exact_iff_div10`).
* Art. 106 c): "nos três dias anteriores" is days `R - 3 .. R - 1`, plus day `R`.
* Art. 109 n.º 4: "hora do seu encerramento normal" is 19:00, the end of admission of art. 111 n.º 1.
* Art. 121 n.º 4: every member present votes for or against; the casting vote decides a tie.

## Notes (not findings)
* Art. 77 n.º 1 refers to "os processos previstos no número anterior", but it is n.º 1: the intended reference is art. 76
  (agreement or sortition). The rule is unaffected.
* `late_interruption_rule`: art. 109 n.º 4 adds anything to n.º 3 only for interruptions that start after 16:00;
  before that, failing to resume by 19:00 already means more than three hours.
* `casting_vote_only_four_present`: with the art. 84 quorum (3 to 5 of 5 members present), the casting vote of
  art. 121 n.º 4 can only decide when exactly 4 are present.

## Findings
None.

## Left out
Art. 17 n.ºs 2, 4, 5, 6, 34 n.º 1 (form of publication beyond the two newspapers), 47 n.ºs 1-6, 9 (procedural
addressees of notices and orders), 59 n.º 2 (joint liability), 65 n.º 1 publication duty, 66 n.º 2 initiative of the
division, 82 n.º 3, 94 n.ºs 1, 3, 103 n.º 1, 105 n.º 2, 121 n.ºs 1-3: competences, communications and formalities with
no decidable condition beyond what is encoded.
-/

namespace Law.Acts.LO_4_2000.P013

/-! Nat numbers (`Law.Date.toDays`) and minutes since 00:00 are plain `Nat` so that `omega` sees them. -/

/-! ## Popular initiative (art. 17) -/

/-- Source: LO 4/2000 [corpo] art. 17 n.º 1 (vigor 1900-01-01). The president of the assembly rejects the popular
initiative liminarly only when the legal requirements are manifestly not met; otherwise it is admitted. -/
def initiativeAdmitted (manifestlyNonCompliant : Bool) : Bool := !manifestlyNonCompliant

/-- Source: LO 4/2000 [corpo] art. 17 n.º 3 (vigor 1900-01-01). The ad hoc commission appraises the initiative within
15 days (counted from its constitution, which the text does not fix). -/
def commissionAppraisalInTime (constituted appraised : Nat) : Bool := appraised ≤ constituted + 15

/-! ## Publicity and declarations (arts. 34, 38) -/

/-- Source: LO 4/2000 [corpo] art. 34 n.ºs 1 a 3 (vigor 1900-01-01). Publication by edital within 3 days of the
setting of the date and by notice in two daily newspapers; communication of date and questions to STAPE and the CNE
at the moment of publication. -/
def publicityOk (setDate edital : Nat) (dailyNewspapers : Nat) (communicatedStape communicatedCne : Nat) : Bool :=
  decide (edital ≤ setDate + 3) && decide (dailyNewspapers ≥ 2) &&
  communicatedStape == edital && communicatedCne == edital

/-- Source: LO 4/2000 [corpo] art. 38 (vigor 1900-01-01). Parties and coalitions file the declaration of art. 37
n.º 2 with the CNE by the 15th day after the convocation. -/
def partyDeclarationInTime (convocation filed : Nat) : Bool := filed ≤ convocation + 15

/-! ## Electorate (art. 35) -/

inductive Origin where
  | portuguese
  | lusophone
  | euMember
  | other
  deriving DecidableEq, Repr

structure Voter where
  origin : Origin
  /-- Registered (recenseado) in the area of the municipality or freguesia. -/
  registeredInArea : Bool
  /-- Legally resident in Portugal since this day; `none`, no legal residence. -/
  legalResidenceSince : Option Date
  /-- The day on which the right to take part is assessed. -/
  today : Date
  /-- Reciprocity: Portuguese citizens enjoy the equal right in the voter's state. -/
  reciprocal : Bool
  deriving Repr

/-- Source: LO 4/2000 [corpo] art. 35 n.ºs 1 a 3 (vigor 1900-01-01). Who takes part: Portuguese registered in the
area; lusophone citizens with legal residence for more than two years, registered, with reciprocity; EU citizens
registered, with reciprocity. No other foreign national. -/
def mayVote (v : Voter) : Bool :=
  v.registeredInArea &&
  match v.origin with
  | .portuguese => true
  | .lusophone => (v.legalResidenceSince.any fun d =>
      decide (Law.Prazos.addMonths d 24 < v.today)) && v.reciprocal
  | .euMember => v.reciprocal
  | .other => false

theorem other_foreigners_excluded (v : Voter) (h : v.origin = .other) : mayVote v = false := by
  simp [mayVote, h]

/-- Resident since 10 January 2024: a lusophone takes part from 11 January 2026 on. -/
example : [10, 11].map (fun d => mayVote
    ⟨.lusophone, true, some ⟨2024, 1, 10⟩, ⟨2026, 1, d⟩, true⟩) = [false, true] := by decide

/-! ## Campaign (arts. 47, 48, 53, 59, 60) -/

/-- Source: DL 406/1974 [corpo] art. 11 (vigor 1900-01-01). Default end limit of meetings: 0:30, except in closed
venues, theatres, buildings without residents or with the residents' written consent. -/
def baseMeetingLimit : Nat := 24 * 60 + 30

/-- Source: LO 4/2000 [corpo] art. 47 n.º 7 (vigor 1900-01-01). During the campaign the limit of DL 406/74 art. 11 is
extended to 02:00. `exempt` covers the exceptions of art. 11 where no limit applies. -/
def campaignMeetingEndOk (exempt : Bool) (endTime : Nat) : Bool :=
  exempt || decide (endTime ≤ 26 * 60)

theorem campaign_extends_base (e : Nat) (h : e ≤ baseMeetingLimit) : campaignMeetingEndOk false e = true := by
  unfold baseMeetingLimit at h; simp [campaignMeetingEndOk]; omega

/-- Source: DL 406/1974 [corpo] art. 14 n.º 1 (vigor 1900-01-01). General appeal: 15 days, to the ordinary courts. -/
def baseAppealDays : Nat := 15

/-- Source: LO 4/2000 [corpo] art. 47 n.º 8 (vigor 1900-01-01). In the campaign the appeal of DL 406/74 art. 14 n.º 1 is
lodged within one day, with the Tribunal Constitucional. -/
def campaignAppealInTime (decision lodged : Nat) : Bool := lodged ≤ decision + 1

/-- Source: LO 4/2000 [corpo] art. 47 n.º 3 (vigor 1900-01-01). Parades may take place on any day and at any hour,
subject only to freedom of work and traffic, public order and citizens' rest (judgment inputs). -/
def paradeAllowed (respectsWorkTraffic publicOrder restPeriod : Bool) : Bool :=
  respectsWorkTraffic && publicOrder && restPeriod

/-- Source: LO 4/2000 [corpo] art. 47 n.º 6 (vigor 1900-01-01). Police presence at a party meeting only on request of
its competent organs; without a request the organiser is responsible for order. -/
def organiserResponsibleForOrder (policeRequested : Bool) : Bool := !policeRequested

/-- Source: LO 4/2000 [corpo] art. 48 n.ºs 1 e 2 (vigor 1900-01-01). Sound propaganda needs no authorisation or
notice; it is not admitted before 08:00 or after 23:00, without prejudice to art. 47 n.º 7 (rallies until 02:00).
`t` is the minute of the day (0 .. 1439). -/
def soundAllowed (atCampaignRally : Bool) (t : Nat) : Bool :=
  decide (8 * 60 ≤ t ∧ t ≤ 23 * 60) || (atCampaignRally && decide (t ≤ 2 * 60))

/-- Between 23:00 and 02:00 sound propaganda is lawful only at the rallies of art. 47 n.º 7. -/
theorem night_sound_only_rallies (t : Nat) (h : t ≤ 2 * 60) :
    soundAllowed true t = true ∧ soundAllowed false t = false := by
  simp [soundAllowed]; omega

/-- Source: LO 4/2000 [corpo] art. 53 n.ºs 1 e 2 (vigor 1900-01-01). Private and cooperative publications that wish to
carry campaign material communicate it to the CNE by three days before the campaign starts (12th day before, art. 45),
i.e. by day `R - 15`. -/
def publicationCommunicationInTime (referendum communicated : Nat) : Bool := communicated + 15 ≤ referendum

/-- Source: LO 4/2000 [corpo] art. 53 n.ºs 1 e 2 (vigor 1900-01-01). Consequences of the communication: a publication
that communicated owes equal treatment and is entitled to the indemnity of art. 165; one that did not need not carry
campaign material (except what the CNE sends, which it must carry in either case) and has no indemnity. -/
structure PublicationStatus where
  equalTreatmentDuty : Bool
  indemnityRight : Bool
  deriving DecidableEq, Repr

/-- Source: LO 4/2000 [corpo] art. 53 n.ºs 1 e 2 (vigor 1900-01-01). -/
def publicationStatus (communicatedInTime : Bool) : PublicationStatus :=
  if communicatedInTime then ⟨true, true⟩ else ⟨false, false⟩

/-- Source: LO 4/2000 [corpo] art. 59 n.º 1 (vigor 1900-01-01). From the publication of the convocation until 20 days
after the referendum, tenants of urban buildings may use them for the campaign whatever the lease says, including
by sublease for no more than the rent. -/
def campaignUseAllowed (convocationPublished referendum today : Nat) (subleaseRent : Option Nat) (rent : Nat) : Bool :=
  decide (convocationPublished ≤ today) && decide (today ≤ referendum + 20) &&
  match subleaseRent with
  | none => true
  | some s => decide (s ≤ rent)

/-- Source: LO 4/2000 [corpo] art. 60 n.º 1 (vigor 1900-01-01). Free telephones: one per freguesia where the party or
group campaigns. -/
def freePhones (freguesiasWithActivity : Nat) : Nat := freguesiasWithActivity

/-- Source: LO 4/2000 [corpo] art. 60 n.º 2 (vigor 1900-01-01). The request may be made from the convocation; the
installation is due within five days of the request. -/
def phoneInstallationOk (convocation request installed : Nat) : Bool :=
  decide (convocation ≤ request) && decide (installed ≤ request + 5)

/-! ## Accounts (arts. 64, 65) -/

/-- Source: LO 4/2000 [corpo] art. 64 (vigor 1900-01-01). Within 90 days of the official proclamation each party or
group files itemised accounts with the CNE and publishes them in two of the most read newspapers of the authority. -/
def accountsFiledOk (proclamation filed : Nat) (newspapers : Nat) : Bool :=
  decide (filed ≤ proclamation + 90) && decide (newspapers ≥ 2)

/-- Stage of the accounts review. -/
inductive AccountsOutcome where
  | approved
  | regularised
  | referredToTdC
  deriving DecidableEq, Repr

/-- Source: LO 4/2000 [corpo] art. 65 n.ºs 1 a 3 (vigor 1900-01-01). The CNE appraises within 90 days; if irregular it
asks for regularised accounts within 15 days; if irregularities not immediately remediable persist it refers them to
the Tribunal de Contas, which decides within 30 days. -/
def accountsOutcome (irregular stillIrregularAfterNew : Bool) : AccountsOutcome :=
  if !irregular then .approved else if stillIrregularAfterNew then .referredToTdC else .regularised

/-- Source: LO 4/2000 [corpo] art. 65 n.ºs 1 a 3 (vigor 1900-01-01). Deadlines of each step (CNE: 90 days from filing;
party: 15 days from notification; Tribunal de Contas: 30 days from referral). -/
def cneAppraisalInTime (filed appraised : Nat) : Bool := appraised ≤ filed + 90
def newAccountsInTime (notified refiled : Nat) : Bool := refiled ≤ notified + 15
def tdcDecisionInTime (referred decided : Nat) : Bool := decided ≤ referred + 30

/-! ## Polling assemblies and mesa (arts. 66, 77, 82, 84, 88) -/

/-- Source: LO 4/2000 [corpo] art. 66 n.ºs 1 e 2 (vigor 2020-11-12). One polling assembly per freguesia; it is divided
into sections when its electorate is "sensivelmente superior a 1000" (judgment). -/
def mustDivide (sensiblyAbove1000 : Bool) : Bool := sensiblyAbove1000

/-- Source: LO 4/2000 [corpo] art. 66 n.º 2 (vigor 2020-11-12). Least number of sections so that none exceeds 1000
electors (the soft target, "sempre que possível"). -/
def minSections (electors : Nat) : Nat := (electors + 999) / 1000

theorem minSections_fits (E : Nat) : E ≤ 1000 * minSections E := by
  unfold minSections; omega

/-- Source: LO 4/2000 [corpo] art. 77 n.ºs 1 e 2 (vigor 1900-01-01). The names of the mesa members are posted within two
days; any elector may complain to the judge within the same two days; the judge decides within one day. -/
def designationComplaintOk (designation posted complained decided : Nat) : Bool :=
  decide (posted ≤ designation + 2) && decide (complained ≤ designation + 2) && decide (decided ≤ complained + 1)

/-- Source: LO 4/2000 [corpo] art. 72 n.º 2 (vigor 1900-01-01). The mesa has a president, a vice-president, a
secretary and two tellers: 5 members. -/
def mesaSize : Nat := 5

/-- Source: LO 4/2000 [corpo] art. 82 n.º 1 (vigor 1900-01-01). One hour after the time set for opening (08:00, art.
105), if the mesa could not be constituted for lack of the indispensable members, the president of the junta, with
the agreement of the majority of the delegates present, designates substitutes. -/
def initialSubstitutionAllowed (now : Nat) (mesaConstituted : Bool) (delegatesPresent agree : Nat) : Bool :=
  decide (8 * 60 + 60 ≤ now) && !mesaConstituted && decide (delegatesPresent < 2 * agree) &&
  decide (agree ≤ delegatesPresent)

/-- With no delegate present the literal majority cannot be formed. -/
theorem no_delegates_no_substitute (now : Nat) (a : Nat) :
    initialSubstitutionAllowed now false 0 a = false := by
  simp [initialSubstitutionAllowed]; omega

/-- Source: LO 4/2000 [corpo] art. 82 n.º 2 (vigor 1900-01-01). Once constituted, a missing member is replaced by the
president with the agreement of the majority of the remaining members and the delegates present. -/
def laterSubstitutionAllowed (remainingMembers delegatesPresent agree : Nat) : Bool :=
  decide (remainingMembers + delegatesPresent < 2 * agree) && decide (agree ≤ remainingMembers + delegatesPresent)

/-- Source: LO 4/2000 [corpo] art. 84 (vigor 1900-01-01). During the operations a majority of the mesa members must be
present, including the president or the vice-president. -/
def quorum (membersPresent : Nat) (presidentPresent vicePresent : Bool) : Bool :=
  decide (mesaSize < 2 * membersPresent) && decide (membersPresent ≤ mesaSize) && (presidentPresent || vicePresent)

theorem quorum_min_three (n : Nat) (p v : Bool) (h : quorum n p v = true) : 3 ≤ n ∧ n ≤ 5 := by
  simp [quorum, mesaSize] at h; omega

/-- Source: LO 4/2000 [corpo] art. 88 n.º 1 (vigor 1900-01-01). Delegates may not be detained during the polling
except for a crime punishable with prison above three years and in flagrante delito. -/
def delegateDetentionAllowed (duringPolling flagrante : Bool) (maxPenaltyMonths : Nat) : Bool :=
  !duringPolling || (flagrante && decide (maxPenaltyMonths > 36))

/-! ## Ballots and secrecy (arts. 94, 103) -/

/-- Source: LO 4/2000 [corpo] art. 94 n.º 2 (vigor 2011-12-01). Ballots sent to each assembly: as many as its electors
plus 10 % (rounded up; the text does not say how to round). -/
def ballotsRequired (electors : Nat) : Nat := electors + (electors + 9) / 10

/-- The exact "electors + 10 %" is a whole number iff the electorate is a multiple of 10. -/
theorem exact_iff_div10 (E : Nat) : (∃ b, 10 * b = 11 * E) ↔ E % 10 = 0 := by
  constructor
  · rintro ⟨b, hb⟩; omega
  · intro h; exact ⟨11 * (E / 10), by omega⟩

theorem ballotsRequired_bounds (E : Nat) : 11 * E ≤ 10 * ballotsRequired E ∧ 10 * ballotsRequired E < 11 * E + 10 := by
  unfold ballotsRequired; omega

/-- Source: LO 4/2000 [corpo] art. 103 n.º 2 (vigor 1900-01-01). Inside the polling station and outside it up to 500 m
nobody may reveal how they voted or will vote. -/
def revealingProhibited (insideAssembly : Bool) (distanceMetres : Nat) : Bool :=
  insideAssembly || decide (distanceMetres ≤ 500)

/-! ## Polling day (arts. 105, 106, 107, 109, 111, 121) -/

/-- Source: LO 4/2000 [corpo] art. 105 n.º 1 (vigor 1900-01-01). The assembly opens at 08:00, after the mesa is
constituted. -/
def openingTime : Nat := 8 * 60

/-- Source: LO 4/2000 [corpo] art. 111 n.º 1 (vigor 1900-01-01). Electors are admitted until 19:00. -/
def admissionEnd : Nat := 19 * 60

/-- Source: LO 4/2000 [corpo] art. 106 a) b) c) (vigor 1900-01-01). The assembly cannot open if the mesa cannot be
constituted, if there is grave disturbance of public order in the freguesia on the day, or a grave calamity in the
freguesia on the day or in the three days before (`calamityDays` lists the days of calamity). -/
def mayOpen (referendum : Nat) (mesaConstituted disturbanceOnDay : Bool) (calamityDays : List Nat) : Bool :=
  mesaConstituted && !disturbanceOnDay &&
  !calamityDays.any (fun d => decide (referendum ≤ d + 3 ∧ d ≤ referendum))

theorem calamity_four_days_before_irrelevant (R : Nat) :
    mayOpen (R + 4) true false [R] = true ∧ mayOpen (R + 3) true false [R] = false := by
  simp [mayOpen]

/-- Source: LO 4/2000 [corpo] art. 107 n.ºs 1 e 2 (vigor 1900-01-01). Remediable irregularities are remedied by the
mesa; if not remedied within the two hours after the opening, the assembly is declared closed. -/
def closedForIrregularity (opened : Nat) (remediedAt : Option Nat) : Bool :=
  match remediedAt with
  | none => true
  | some t => decide (opened + 120 < t)

/-- Source: LO 4/2000 [corpo] art. 109 n.º 1 a) b) c) (vigor 1900-01-01). Operations must be interrupted, on pain of
nullity, for grave disturbance affecting the genuineness of the vote, the disturbances of art. 124 n.ºs 2–3, or grave
calamity in the freguesia. -/
def mustInterrupt (gravDisturbance art124Disturbance calamity : Bool) : Bool :=
  gravDisturbance || art124Disturbance || calamity

/-- Source: LO 4/2000 [corpo] art. 109 n.ºs 3 e 4 (vigor 1900-01-01). An interruption starting at `start` and lasting
`len` minutes (resumption at `start + len`) nullifies the vote if it exceeds three hours, or if the operations were
not resumed by the normal closing hour (19:00) unless all registered electors had already voted. -/
def interruptionNullifies (start len : Nat) (allRegisteredVoted : Bool) : Bool :=
  decide (180 < len) || (decide (admissionEnd < start + len) && !allRegisteredVoted)

/-- n.º 4 adds to n.º 3 only for interruptions that start after 16:00: before then, missing 19:00 already means more than
three hours; after then, a shorter interruption not resumed by 19:00 nullifies the vote. -/
theorem late_interruption_rule (s len : Nat) :
    (s ≤ 16 * 60 → admissionEnd < s + len → 180 < len) ∧
    (16 * 60 < s → s ≤ admissionEnd →
      ∃ l, l ≤ 180 ∧ interruptionNullifies s l false = true) := by
  unfold admissionEnd
  refine ⟨fun h1 h2 => by omega, fun h1 h2 => ⟨180, by omega, ?_⟩⟩
  simp [interruptionNullifies, admissionEnd]; omega

/-- Source: LO 4/2000 [corpo] art. 111 n.ºs 1 a 3 (vigor 1900-01-01). An elector may vote if admitted by 19:00 (after
that only those present); the president closes the vote as soon as all registered electors have voted or, after
19:00, as soon as all present have voted. -/
def mayBeAdmitted (arrival : Nat) : Bool := decide (arrival ≤ admissionEnd)

/-- Source: LO 4/2000 [corpo] art. 111 n.º 3 (vigor 1900-01-01). -/
def mustCloseVote (now : Nat) (allRegisteredVoted allPresentVoted : Bool) : Bool :=
  allRegisteredVoted || (decide (admissionEnd < now) && allPresentVoted)

/-- Source: LO 4/2000 [corpo] art. 121 n.º 4 (vigor 1900-01-01). Mesa deliberations: absolute majority of the members
present, the president having the casting vote. `yes + no = present`. -/
def deliberationPasses (yes no : Nat) (presidentVotesYes : Bool) : Bool :=
  decide (no < yes) || (decide (yes = no) && presidentVotesYes)

/-- With the art. 84 quorum (3–5 members present), the casting vote can decide only when exactly 4 are present. -/
theorem casting_vote_only_four_present (y n : Nat) (p v : Bool) (hq : quorum (y + n) p v = true) (ht : y = n) :
    y + n = 4 := by
  have := quorum_min_three _ p v hq; omega

end Law.Acts.LO_4_2000.P013
