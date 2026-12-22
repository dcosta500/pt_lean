import Law.Common
import Law.Profissoes.Ordens

/-!
# Lei 117/2015 (Estatuto da Ordem dos Médicos), batch 022: transitional rules, elections and organs

## Articles formalized
* `[decreto]` art. 3 (current organs and mandates kept; old regulations survive if compatible until the new
  ones; new regulations within 180 days of entry into force), art. 6 (entry into force 30 days after
  publication, 2015-08-31 → 2015-09-30).
* `[anexo]` (Estatuto): art. 12 (4-year mandates, at most two consecutive in the same office), 15 (lists,
  30 % suplentes, 40 % gender rule with the 20 % exception, 150 proposers or 10 %, electoral commission),
  16 (eligibility; 5 years for bastonário and for non-doctor members; union / employer bodies excluded),
  18 (dismissal: > 20 % voters, ¾ of the assembleia de representantes, consequences, provisional commission
  and 90-day elections, provedor, colégios), 21 and 30 (mesas: 3 members, simple majority), 23 (sub-regional
  assembly: meetings, triggers, 15-day notice), 24 (conselho sub-regional 5 + 2 suplentes), 27 (RA budgets
  by 15 November), 32–34 (regional assembly: meetings, notice, triggers, majority, 10 % binding threshold,
  agenda), 35 (conselho regional 11 + 3 suplentes), 37 (conselho regional: every 15 days, majority, casting
  vote), 39 (conselho fiscal regional 3 + 2 suplentes), 41–42 (bastonário: candidacies, absolute majority,
  runoff), 46 (permanent impediment: election within 90 days), 47 (assembleia de representantes: seats per
  circle), 50–51 (AR meetings, triggers, notice, quorum), 54 (conselho nacional plenary quorum).
* Out-of-batch facts defined locally with their own `Source:` line (all read from the DB in this session):
  Estatuto art. 2 n.º 1 (three regions), art. 52 n.º 1 (conselho nacional composition), Lei 2/2013 art. 16
  n.º 2 (seniority caps, via `Ordens.lappCap`), art. 15 n.º 5 (via `Ordens.lappMandateOk`), CRP art. 126
  n.º 1 (via `Ordens.crp126`).

## Modelling choices and readings
* Days are calendar days (`Law.Date.toDays`). A notice "com a antecedência mínima de N dias" is
  `notice + N ≤ meeting`. Durations of mandates are in months.
* "Maioria simples" in an election by lists = strict plurality; in a deliberation = yes > no. "Maioria de três
  quartos dos membros efetivos" = yes ≥ ¾ of the members. Percentages of a population are strict when the
  text says "superior" (> 20 %, > 10 %) and inclusive otherwise ("10 % dos médicos" proposing a list).
* Art. 15 n.º 3: "150 médicos ou, em alternativa, 10 %" = either threshold suffices (`proposers_iff_min`).
* Art. 41 n.º 2: "representativas de todas as regiões" is read minimally: at least one subscriber from each of
  the three regions (art. 2 n.º 1). Art. 47 n.º 2: "mais um por cada 500 médicos ou fração superior a 250"
  counts the doctors above the first 500.
* Judgment facts ("falta grave", "incumprimento grave e reiterado", "comprovada urgência", "interesses da
  respetiva sub-região", non-contradiction with the Estatuto) are `Bool` inputs.

## FINDINGS
* `subregional_cycle_inside_mandate`, `cycles_coincide_only_every_12`: depends on the reading.
  Art. 23 n.º 1 (text in force 2024-04-01) has the sub-regional assembly meet «ordinariamente de
  três em três anos, para eleger a mesa da assembleia da sub-região e os membros do conselho
  médico», while art. 12 fixes «O mandato dos titulares dos órgãos eleitos é de quatro anos» and
  art. 32 has the regional assembly elect «de quatro em quatro anos». In anexo III, the original
  text, the three articles say three years. The amending act, Lei 9/2024, is not in the DB, but the
  DB gives art. 23 as amended by its art. 2: n.º 3 lost «publicado em jornal diário da região» and
  n.º 1 kept the three years. That the amendment went through art. 23 and left n.º 1 as it was
  favours the second reading.
  - Art. 23 n.º 1 kept a period that the 2024 amendment forgot to adjust when it took arts. 12 and
    32 to four years. Each ordinary sub-regional election falls one year before the end of the
    mandate it renews, so either the mandates of the mesa and the conselho sub-regional last three
    years (against art. 12) or the election has no vacancy to fill. The two cycles coincide only
    every 12 years.
  - Art. 23 n.º 1 is a special rule for the sub-region, which renews its organs every three years.
    No defect. No theorem encodes this reading.

## Notes (not findings)
* `special_suplentes_no_uniform_rounding`: the suplentes fixed by arts. 24 n.º 3 (5 → 2), 35 n.º 2 (11 → 3)
  and 39 n.º 2 (3 → 2) match no single rounding of the 30 % rule of art. 15 n.º 1; they are special rules
  ("salvo disposição legal expressa em contrário").
* `three_member_list_needs_suplentes`: the 40 % rule (art. 15 n.º 2) is infeasible for the 3 effective members
  of a mesa or conselho fiscal regional alone; it is feasible once the suplentes, which art. 15 n.º 1 makes
  part of the list, are counted (3 + 2 = 5).
* `art42_eq_crp126`: art. 42 n.º 1 reproduces CRP art. 126 n.º 1 (as Lei 2/2013 art. 15 n.º 9 requires);
  art. 42 has no deadline for the runoff (CRP art. 126 n.º 2 has 21 days) and a tied runoff elects nobody
  (`runoff_tie_no_winner`). `om_seniority_ok`: art. 16 n.º 2 is within Lei 2/2013 art. 16 n.º 2 under both
  readings of "presidente". `art12_eq_lapp`: art. 12 coincides with Lei 2/2013 art. 15 n.º 5.
* `cr_tie_never_absolute`: art. 37 «maioria simples de votos de todos os seus membros, tendo o seu presidente
  voto de qualidade»: if read as a majority of all 11 members, the casting vote can only matter if counted as
  an extra vote (a tie never reaches 6). The main definition uses yes > no with the casting vote on a tie.
* `half_plus_one_stricter`: art. 51 n.º 2 «metade e mais um», read literally, needs one more member than an
  absolute majority when the assembly has an odd size.
* `dismissal_stricter_than_binding`: a regional assembly with 11–20 % voters binds (art. 34 n.º 2) but cannot
  dismiss an organ (art. 18 n.º 1, special rule). `cn_quorum_conditions_independent`: art. 54 n.º 1's two
  conditions are independent. Art. 23 n.º 1 says "conselho médico" for the conselho sub-regional (art. 22 b)
  and 24); naming slip. Art. 47 n.º 2 gives a circle 2 seats however few doctors it has (`seats_small`).

## Left out
Purely organisational content: art. 15 n.º 5 (programmes), art. 35 n.ºs 4–5 beyond the participation right,
art. 39 n.º 4 and art. 50 n.º 1's reference to art. 49 c), art. 54 n.º 2 (minutes of the comissão permanente),
art. 47 n.ºs 4–5 (non-voting participation, rotating seat), the D'Hondt allocation itself (art. 47 n.º 1).
-/

namespace Law.Acts.Lei_117_2015.P022

open Law
open Law.Profissoes

/-! ## Generic helpers -/

/-- Strict plurality: list `w` beats every rival list. -/
def plurality (w : Nat) (others : List Nat) : Prop := ∀ x ∈ others, x < w

/-- Notice given at least `n` calendar days before the meeting. -/
def noticeOk (notice meeting : Date) (n : Nat) : Prop := notice.toDays + n ≤ meeting.toDays

/-! ## Entry into force and transitional rules (`[decreto]`) -/

/-- Source: Lei 117/2015 [decreto] art. 6 (vigor 1900-01-01). Publication date (DR 169/2015, 2015-08-31). -/
def publication : Date := ⟨2015, 8, 31⟩

/-- Source: Lei 117/2015 [decreto] art. 6 (vigor 1900-01-01). "entra em vigor 30 dias após a sua publicação". -/
def entryIntoForce : Date := publication.addDays 30

theorem entryIntoForce_eq : entryIntoForce = ⟨2015, 9, 30⟩ := by decide +kernel

/-- Source: Lei 117/2015 [decreto] art. 3 n.º 3 (vigor 1900-01-01). Regulations of the Estatuto approved
within 180 days of entry into force. -/
def regulationsDeadline : Date := entryIntoForce.addDays 180

theorem regulationsDeadline_eq : regulationsDeadline = ⟨2016, 3, 28⟩ := by decide +kernel

/-- Source: Lei 117/2015 [decreto] art. 3 n.º 2 (vigor 1900-01-01). An old regulation of the Ordem stays in
force until the new regulation is approved, if it does not contradict the Estatuto. -/
def oldRegulationInForce (newApproved contradictsEstatuto : Bool) : Bool :=
  !newApproved && !contradictsEstatuto

/-- Source: Lei 117/2015 [decreto] art. 3 n.º 1 (vigor 1900-01-01); Lei 117/2015 [anexo] art. 12
(vigor 2024-04-01). Duration (months) of a mandate: a mandate in course at entry into force keeps its
initially defined duration; any other is four years. -/
def mandateMonths (inCourseAtEntry : Bool) (initialMonths : Nat) : Nat :=
  if inCourseAtEntry then initialMonths else 48

/-! ## Mandates (`[anexo]` art. 12) -/

/-- Source: Lei 117/2015 [anexo] art. 12 (vigor 2024-04-01). A career (durations in months of consecutive
mandates in the same office) is lawful iff it has at most two mandates, each at most four years (shorter
ones arise from arts. 18 n.º 5 and 46). -/
def art12CareerOk (c : List Nat) : Prop := c.length ≤ 2 ∧ ∀ d ∈ c, d ≤ 48

/-- Art. 12 is exactly the Lei 2/2013 art. 15 n.º 5 frame (four years, renewable once). -/
theorem art12_eq_lapp : art12CareerOk = Ordens.lappMandateOk := rfl

/-! ## Lists and candidacies (`[anexo]` art. 15) -/

/-- Source: Lei 117/2015 [anexo] art. 15 n.º 1 (vigor 2024-04-01). Suplentes "na proporção de 30 %" of the
effective members, read exactly. -/
def suplentesExact (eff sup : Nat) : Prop := 10 * sup = 3 * eff

def supCeil (eff : Nat) : Nat := (3 * eff + 9) / 10
def supFloor (eff : Nat) : Nat := 3 * eff / 10
def supNearest (eff : Nat) : Nat := (3 * eff + 5) / 10

/-- Source: Lei 117/2015 [anexo] art. 24 n.ºs 1 and 3 (vigor 1900-01-01). Conselho sub-regional: 5
members (presidente, vice-presidente, secretário and two others); lists include two suplentes. -/
def csrEffectives : Nat := 5
/-- Source: Lei 117/2015 [anexo] art. 24 n.º 3 (vigor 1900-01-01). Two suplentes. -/
def csrSuplentes : Nat := 2
/-- Source: Lei 117/2015 [anexo] art. 35 n.ºs 1–2 (vigor 1900-01-01). Conselho regional: 11 members. -/
def crEffectives : Nat := 11
/-- Source: Lei 117/2015 [anexo] art. 35 n.º 2 (vigor 1900-01-01). Three suplentes. -/
def crSuplentes : Nat := 3
/-- Source: Lei 117/2015 [anexo] art. 39 n.ºs 1–2 (vigor 2024-04-01). Conselho fiscal regional: three
members, lists with two suplentes. -/
def cfrEffectives : Nat := 3
/-- Source: Lei 117/2015 [anexo] art. 39 n.º 2 (vigor 2024-04-01). Two suplentes. -/
def cfrSuplentes : Nat := 2
/-- Source: Lei 117/2015 [anexo] art. 21 n.º 1 (vigor 1900-01-01); Lei 117/2015 [anexo] art. 30 n.º 1
(vigor 2024-04-01). Mesas of the sub-regional and regional assemblies: presidente, vice-presidente
(substitutes the presidente) and secretário. -/
def mesaEffectives : Nat := 3

/-- The special suplente counts match no single rounding of the 30 % rule. -/
theorem special_suplentes_no_uniform_rounding :
    ¬ suplentesExact csrEffectives csrSuplentes ∧ ¬ suplentesExact crEffectives crSuplentes ∧
    ¬ suplentesExact cfrEffectives cfrSuplentes ∧
    supCeil crEffectives ≠ crSuplentes ∧ supFloor csrEffectives ≠ csrSuplentes ∧
    supNearest cfrEffectives ≠ cfrSuplentes ∧ supCeil cfrEffectives ≠ cfrSuplentes := by
  unfold suplentesExact; decide

/-- Source: Lei 117/2015 [anexo] art. 15 n.º 2 (vigor 2024-04-01). A list of `n` names with `w` of one sex
complies iff each sex is at least 40 % of it, unless the less represented sex is below 20 % of the
electorate (`minSex` of `electorate`). -/
def listGenderOk (n w minSex electorate : Nat) : Prop :=
  5 * minSex < electorate ∨ Ordens.genderOk n w

/-- Without the 20 % exception, 3 effective names alone cannot comply; with the 2 suplentes counted they can. -/
theorem three_member_list_needs_suplentes (m e : Nat) (he : ¬ 5 * m < e) :
    (∀ w, ¬ listGenderOk cfrEffectives w m e) ∧
    ∃ w, listGenderOk (cfrEffectives + cfrSuplentes) w m e := by
  unfold listGenderOk Ordens.genderOk cfrEffectives cfrSuplentes
  refine ⟨fun w h => ?_, ⟨2, Or.inr (by omega)⟩⟩
  rcases h with h | ⟨h1, h2, h3⟩ <;> omega

/-- Source: Lei 117/2015 [anexo] art. 15 n.º 3 (vigor 2024-04-01). A list is proposed by at least 150
doctors or, alternatively, by 10 % of the doctors inscribed in the area (with full rights). -/
def proposersOk (proposers inscribedInArea : Nat) : Prop :=
  150 ≤ proposers ∨ inscribedInArea ≤ 10 * proposers

/-- The effective threshold is the smaller of 150 and ⌈10 %⌉: below 1 500 inscribed the 10 % route is easier. -/
theorem proposers_iff_min (p n : Nat) : proposersOk p n ↔ min 150 ((n + 9) / 10) ≤ p := by
  unfold proposersOk; omega

/-- Source: Lei 117/2015 [anexo] art. 15 n.º 4 (vigor 2024-04-01). The electoral commission: the mesa of the
assembly plus one delegate per competing list. -/
def electoralCommissionSize (mesa lists : Nat) : Nat := mesa + lists

/-! ## Eligibility (`[anexo]` art. 16) -/

inductive Seat | bastonario | otherOrgan
  deriving DecidableEq, Repr

/-- Source: Lei 117/2015 [anexo] art. 16 n.ºs 1–4 (vigor 2024-04-01). A doctor is eligible iff effective
member, inscription in force, full rights, not in the governing bodies of a health-sector union or
employer association, and, for bastonário, at least five years of inscription. A non-doctor member to be
elected needs at least five years of professional experience (and the same n.º 4 exclusion). -/
def eligible (seat : Seat) (isDoctor effectiveMember inForce fullRights inUnionOrEmployerBody : Bool)
    (yearsInscribed yearsExperience : Nat) : Prop :=
  inUnionOrEmployerBody = false ∧
  if isDoctor then
    effectiveMember = true ∧ inForce = true ∧ fullRights = true ∧
      (seat = .bastonario → 5 ≤ yearsInscribed)
  else 5 ≤ yearsExperience

/-- Source: Lei 117/2015 [anexo] art. 16 n.º 2 (vigor 2024-04-01). Seniority requirements in the shape of
`Ordens` (only the bastonário has one). -/
def omReq : Ordens.Office → Nat
  | .bastonario => 5
  | _ => 0

/-- Within the Lei 2/2013 art. 16 n.º 2 caps under both readings of "presidente". -/
theorem om_seniority_ok (r : Bool) : Ordens.violations omReq r = [] := by cases r <;> decide

/-! ## Dismissal (`[anexo]` art. 18) -/

/-- Source: Lei 117/2015 [anexo] art. 18 n.º 1 (vigor 2024-04-01). An assembly may end the mandate of an
organ iff convened expressly to assess it, it so decides, and the voters exceed 20 % of the doctors
inscribed in the area. -/
def assemblyDismissal (convenedExpressly decides : Bool) (voters inscribed : Nat) : Prop :=
  convenedExpressly = true ∧ decides = true ∧ 5 * voters > inscribed

/-- Source: Lei 117/2015 [anexo] art. 18 n.º 2 (vigor 2024-04-01). The bastonário is dismissed by three
quarters of the effective members of the assembleia de representantes. -/
def bastonarioDismissed (arMembers yes : Nat) : Prop := 4 * yes ≥ 3 * arMembers

/-- Source: Lei 117/2015 [anexo] art. 52 n.º 1 (vigor 1900-01-01). Seats of the conselho nacional. -/
inductive CnSeat | bastonario | regionalPresident | regionalDesignee | bastonarioNominee
  deriving DecidableEq, Repr

/-- Source: Lei 117/2015 [anexo] art. 18 n.º 3 (vigor 2024-04-01). Dismissal of the bastonário ends his
mandate and those of the members of the conselho nacional he indicated (named by the AR, art. 52 n.º 1). -/
def ceasesWithBastonario : CnSeat → Bool
  | .bastonario | .bastonarioNominee => true
  | _ => false

/-- Source: Lei 117/2015 [anexo] art. 18 n.º 4 (vigor 2024-04-01). Dismissing all or most members of an
organ requires a provisional commission. -/
def needsProvisionalCommission (organSize dismissed : Nat) : Prop :=
  dismissed = organSize ∨ 2 * dismissed > organSize

/-- Source: Lei 117/2015 [anexo] art. 18 n.º 4 (vigor 2024-04-01). The new elections take place within 90
days (of the dismissal). -/
def dismissalElectionOk (dismissal election : Date) : Prop :=
  dismissal.toDays ≤ election.toDays ∧ election.toDays ≤ dismissal.toDays + 90

/-- Source: Lei 117/2015 [anexo] art. 18 n.º 5 (vigor 2024-04-01); Lei 117/2015 [anexo] art. 46
(vigor 1900-01-01). An organ or bastonário elected to replace ends at the normal term of the replaced one. -/
def replacementTermEnd (replacedTermEnd : Date) : Date := replacedTermEnd

/-- Source: Lei 117/2015 [anexo] art. 18 n.º 6 (vigor 2024-04-01). The provedor is dismissed only by the
conselho de supervisão, on grounds of serious misconduct in office. -/
def provedorDismissal (byConselhoSupervisao faltaGrave : Bool) : Bool := byConselhoSupervisao && faltaGrave

/-- Source: Lei 117/2015 [anexo] art. 18 n.º 7 (vigor 2024-04-01). College directorates are dismissed only
by the conselho nacional, for serious and repeated failure; new elections follow. Returns
(dismissed, newElections). -/
def collegeDismissal (byConselhoNacional graveReiterado : Bool) : Bool × Bool :=
  let d := byConselhoNacional && graveReiterado
  (d, d)

/-- Source: Lei 117/2015 [anexo] art. 34 n.º 2 (vigor 1900-01-01). Extraordinary regional assembly
deliberations bind iff the voters exceed 10 % of the doctors inscribed. -/
def extraordinaryBinding (voters inscribed : Nat) : Prop := 10 * voters > inscribed

theorem dismissal_stricter_than_binding :
    (∀ v n, assemblyDismissal true true v n → extraordinaryBinding v n) ∧
    ∃ v n, extraordinaryBinding v n ∧ ¬ assemblyDismissal true true v n := by
  unfold assemblyDismissal extraordinaryBinding
  exact ⟨fun v n h => by omega, 15, 100, by decide⟩

/-! ## Sub-regional organs (`[anexo]` arts. 21, 23, 24) -/

/-- Source: Lei 117/2015 [anexo] art. 21 n.º 2 (vigor 1900-01-01); Lei 117/2015 [anexo] art. 24 n.º 2
(vigor 1900-01-01); Lei 117/2015 [anexo] art. 30 n.º 2 (vigor 2024-04-01); Lei 117/2015 [anexo] art. 35
n.º 3 (vigor 1900-01-01); Lei 117/2015 [anexo] art. 39 n.º 2 (vigor 2024-04-01). The mesas, conselhos
sub-regionais, conselhos regionais and conselhos fiscais regionais are elected by simple majority: the list
with more votes than each rival list. -/
def listElected (w : Nat) (others : List Nat) : Prop := plurality w others

/-- Source: Lei 117/2015 [anexo] art. 23 n.º 1 (vigor 2024-04-01). Years (from a first election) of the
ordinary electoral meetings of the sub-regional assembly: every three years. -/
def subregionalElectionYear (k : Nat) : Nat := 3 * k

/-- Source: Lei 117/2015 [anexo] art. 32 (vigor 2024-04-01). Ordinary electoral meetings of the regional
assembly: every four years. -/
def regionalElectionYear (k : Nat) : Nat := 4 * k

/-- Source: Lei 117/2015 [anexo] art. 12 (vigor 2024-04-01). Mandate of elected office holders, in years. -/
def mandateYears : Nat := 4

/-- Finding that depends on the reading: every ordinary sub-regional election falls strictly inside
the four-year mandate begun at the previous one, while the regional cycle renews mandates exactly at
their end. If art. 23 n.º 1 is a special rule for the sub-region, there is no defect. -/
theorem subregional_cycle_inside_mandate (k : Nat) :
    subregionalElectionYear k < subregionalElectionYear (k + 1) ∧
    subregionalElectionYear (k + 1) < subregionalElectionYear k + mandateYears ∧
    regionalElectionYear (k + 1) = regionalElectionYear k + mandateYears := by
  unfold subregionalElectionYear regionalElectionYear mandateYears; omega

theorem cycles_coincide_only_every_12 (k j : Nat) (h : subregionalElectionYear k = regionalElectionYear j) :
    subregionalElectionYear k % 12 = 0 := by
  unfold subregionalElectionYear regionalElectionYear at *; omega

/-- Source: Lei 117/2015 [anexo] art. 23 n.º 1 (vigor 2024-04-01). At least one meeting a year to assess
the council's activity. -/
def subregionalYearlyOk (activityMeetings : Nat) : Prop := 1 ≤ activityMeetings

/-- Source: Lei 117/2015 [anexo] art. 23 n.º 2 (vigor 2024-04-01). Extraordinary sub-regional assembly:
convened by its president, at the request of 10 % of the doctors inscribed in the sub-region, or at the
request of the president of the regional council. -/
def subregionalExtraordinary (presidentInitiative crPresidentRequest : Bool) (requesters inscribed : Nat) :
    Prop :=
  presidentInitiative = true ∨ crPresidentRequest = true ∨ inscribed ≤ 10 * requesters

/-- Source: Lei 117/2015 [anexo] art. 23 n.º 3 (vigor 2024-04-01). Convocation by the president (or the
vice-president if impeded), at least 15 days in advance, stating day, hour, place and agenda. -/
def subregionalConvocationOk (byPresidentOrVice statesDayHourPlaceAgenda : Bool) (notice meeting : Date) :
    Prop :=
  byPresidentOrVice = true ∧ statesDayHourPlaceAgenda = true ∧ noticeOk notice meeting 15

/-- Source: Lei 117/2015 [anexo] art. 24 n.º 2 (vigor 1900-01-01). Each list identifies the candidates for
presidente, vice-presidente and secretário. -/
def csrListOk (namesPresident namesVice namesSecretary effectives suplentes : Nat) : Prop :=
  namesPresident = 1 ∧ namesVice = 1 ∧ namesSecretary = 1 ∧ effectives = csrEffectives ∧
    suplentes = csrSuplentes

/-! ## Autonomous regions (`[anexo]` art. 27) -/

/-- Source: Lei 117/2015 [anexo] art. 27 (vigor 1900-01-01). The conselhos médicos of the autonomous
regions approve their budgets by 15 November of each year (and submit them to the conselho nacional). -/
def raBudgetOnTime (year : Nat) (approvedOn : Date) : Prop :=
  approvedOn.y = year ∧ approvedOn ≤ (⟨year, 11, 15⟩ : Date)

/-! ## Regional assembly (`[anexo]` arts. 32–34) -/

/-- Source: Lei 117/2015 [anexo] art. 32 (vigor 2024-04-01). At least two meetings a year to assess and
deliberate on the regional council's activity (accounts, plan, budget). -/
def regionalYearlyOk (activityMeetings : Nat) : Prop := 2 ≤ activityMeetings

/-- Source: Lei 117/2015 [anexo] art. 33 n.º 1 (vigor 2024-04-01). Convocation by the president (or vice-
president), on the website and by e-mail, at least 15 days in advance, with day, hour, place and agenda. -/
def regionalConvocationOk (byPresidentOrVice websiteAndEmail statesAgenda : Bool) (notice meeting : Date) :
    Prop :=
  byPresidentOrVice = true ∧ websiteAndEmail = true ∧ statesAgenda = true ∧ noticeOk notice meeting 15

/-- Source: Lei 117/2015 [anexo] art. 33 n.º 2 (vigor 2024-04-01). Extraordinary regional assembly: by its
president, at the request of 10 % of the doctors of the region, or of the regional council's president. -/
def regionalExtraordinary (presidentInitiative crPresidentRequest : Bool) (requesters inscribed : Nat) :
    Prop :=
  presidentInitiative = true ∨ crPresidentRequest = true ∨ inscribed ≤ 10 * requesters

/-- Source: Lei 117/2015 [anexo] art. 34 n.ºs 1–3 (vigor 1900-01-01). Regional assembly deliberation:
only on agenda items; ordinary meetings by simple majority of those present (yes > no); extraordinary
meetings bind only with voters above 10 % of the doctors inscribed. -/
def regionalDeliberationValid (extraordinary onAgenda : Bool) (yes no voters inscribed : Nat) : Prop :=
  onAgenda = true ∧ yes > no ∧ (extraordinary = true → extraordinaryBinding voters inscribed)

/-! ## Regional council (`[anexo]` arts. 35, 37) and conselho fiscal regional (art. 39) -/

/-- Source: Lei 117/2015 [anexo] art. 35 n.º 2 (vigor 1900-01-01). Each list identifies presidente,
vice-presidente, secretário, tesoureiro, the vogais (11 effective in all) and three suplentes. -/
def crListOk (identifiesFourOffices : Bool) (effectives suplentes : Nat) : Prop :=
  identifiesFourOffices = true ∧ effectives = crEffectives ∧ suplentes = crSuplentes

/-- Source: Lei 117/2015 [anexo] art. 35 n.ºs 4–5 (vigor 1900-01-01). A sub-regional council president
may attend (own initiative or invitation) when the sub-region's interests are at stake, and then may see
the agenda and add items. -/
def csrPresidentMayAttend (subregionInterest ownInitiativeOrInvited : Bool) : Bool :=
  subregionInterest && ownInitiativeOrInvited

/-- Source: Lei 117/2015 [anexo] art. 37 (vigor 1900-01-01). The regional council meets at least once every
15 days: gaps (in days) between consecutive meetings never exceed 15. -/
def crMeetingGapsOk (gaps : List Nat) : Prop := ∀ g ∈ gaps, g ≤ 15

/-- Source: Lei 117/2015 [anexo] art. 37 (vigor 1900-01-01). Deliberation of the regional council: simple
majority of votes, the president's casting vote deciding a tie. -/
def crDecides (yes no : Nat) (presidentForYes : Bool) : Prop :=
  yes > no ∨ (yes = no ∧ presidentForYes = true)

/-- Alternative reading of art. 37: "maioria … de todos os seus membros" = more than half of the 11. -/
def crDecidesAllMembers (yes : Nat) : Prop := 2 * yes > crEffectives

/-- Under the all-members reading a tied vote never reaches the majority, so the casting vote is idle
unless counted as an extra vote. -/
theorem cr_tie_never_absolute (yes no : Nat) (hv : yes + no ≤ crEffectives) (ht : yes = no) :
    ¬ crDecidesAllMembers yes := by
  unfold crDecidesAllMembers crEffectives at *; omega

/-! ## Bastonário (`[anexo]` arts. 41, 42, 46) -/

/-- Source: Lei 117/2015 [anexo] art. 2 n.º 1 (vigor 2024-04-01). The Ordem is structured in three regions
(Norte, Centro, Sul). -/
inductive Region | norte | centro | sul
  deriving DecidableEq, Repr

/-- Source: Lei 117/2015 [anexo] art. 41 n.º 2 (vigor 1900-01-01). A candidacy for bastonário: at least
500 subscribing doctors from all regions (read: ≥ 1 per region), with CV and acceptance, filed with the
president of the AR at least 60 days before the election day. -/
def candidacyOk (subs : Region → Nat) (cvAndAcceptance : Bool) (filed election : Date) : Prop :=
  500 ≤ subs .norte + subs .centro + subs .sul ∧
  0 < subs .norte ∧ 0 < subs .centro ∧ 0 < subs .sul ∧
  cvAndAcceptance = true ∧ filed.toDays + 60 ≤ election.toDays

/-- Source: Lei 117/2015 [anexo] art. 42 n.º 1 (vigor 1900-01-01). First round: elected the candidate with
more than half of the validly expressed votes, blanks not counted. -/
def firstRoundElected (w : Nat) (others : List Nat) : Prop := 2 * w > w + Ordens.sumL others

theorem art42_eq_crp126 : firstRoundElected = Ordens.crp126 := rfl

/-- Source: Lei 117/2015 [anexo] art. 42 n.º 2 (vigor 1900-01-01). Runoff between the two most voted
candidates who did not withdraw: elected the one with the majority of valid votes. -/
def runoffElected (w other : Nat) : Prop := w > other

theorem runoff_tie_no_winner (a : Nat) : ¬ runoffElected a a := Nat.lt_irrefl a

/-- Source: Lei 117/2015 [anexo] art. 46 (vigor 1900-01-01). After a permanent impediment the new election
is held within the following 90 days. -/
def impedimentElectionOk (impediment election : Date) : Prop :=
  impediment.toDays < election.toDays ∧ election.toDays ≤ impediment.toDays + 90

/-! ## Assembleia de representantes (`[anexo]` arts. 47, 50, 51) -/

/-- Source: Lei 117/2015 [anexo] art. 47 n.º 2 (vigor 2024-04-01). Seats of an electoral circle with `n`
doctors: two up to 500, plus one per further 500 or fraction above 250. -/
def circleSeats (n : Nat) : Nat :=
  if n ≤ 500 then 2
  else 2 + (n - 500) / 500 + (if (n - 500) % 500 > 250 then 1 else 0)

theorem seats_small (n : Nat) (h : n ≤ 500) : circleSeats n = 2 := by simp [circleSeats, h]

theorem seats_threshold : circleSeats 750 = 2 ∧ circleSeats 751 = 3 ∧ circleSeats 1250 = 3 ∧
    circleSeats 1251 = 4 := by decide

theorem seats_monotone (a b : Nat) (h : a ≤ b) : circleSeats a ≤ circleSeats b := by
  unfold circleSeats
  split <;> split <;> (try split) <;> (try split) <;> omega

/-- Source: Lei 117/2015 [anexo] art. 47 n.ºs 2–3 (vigor 2024-04-01). AR size: elected seats of every
circle plus the ex officio presidents of the sub-regional councils and of the RA conselhos médicos. -/
def arSize (circles : List Nat) (exOfficio : Nat) : Nat :=
  Ordens.sumL (circles.map circleSeats) + exOfficio

/-- Source: Lei 117/2015 [anexo] art. 50 n.ºs 1–2 (vigor 1900-01-01). The AR meets at least twice a year,
and also when requested by the bastonário, the conselho nacional, the conselho fiscal nacional, any
regional council, or 20 % of its members. -/
def arExtraordinary (byBastonarioCnCfnOrCr : Bool) (requesters members : Nat) : Prop :=
  byBastonarioCnCfnOrCr = true ∨ members ≤ 5 * requesters

/-- Source: Lei 117/2015 [anexo] art. 50 n.º 1 (vigor 1900-01-01). At least two ordinary meetings a year. -/
def arYearlyOk (meetings : Nat) : Prop := 2 ≤ meetings

/-- Source: Lei 117/2015 [anexo] art. 51 n.º 1 (vigor 2024-04-01). Convocation at least 20 days ahead, or
10 days in cases of proven urgency. -/
def arNoticeOk (urgent : Bool) (notice meeting : Date) : Prop :=
  noticeOk notice meeting (if urgent then 10 else 20)

/-- Source: Lei 117/2015 [anexo] art. 51 n.º 2 (vigor 2024-04-01). Quorum: half plus one at the set hour;
otherwise 30 minutes later with 40 % of the members. -/
def arQuorum (members atHour after30 : Nat) : Prop :=
  2 * atHour ≥ members + 2 ∨ 5 * after30 ≥ 2 * members

/-- Read literally, "metade e mais um" exceeds an absolute majority by one member for odd sizes. -/
theorem half_plus_one_stricter (k : Nat) :
    2 * (k + 1) > 2 * k + 1 ∧ ¬ (2 * (k + 1) ≥ (2 * k + 1) + 2) := by omega

/-! ## Conselho nacional (`[anexo]` art. 54) -/

/-- Source: Lei 117/2015 [anexo] art. 52 n.º 1 (vigor 1900-01-01). Conselho nacional: bastonário, three
regional presidents, three regional designees, two members proposed by the bastonário. -/
def cnSize : Nat := 1 + 3 + 3 + 2

/-- Source: Lei 117/2015 [anexo] art. 54 n.º 1 (vigor 2024-04-01). The plenary meets as a rule every 15
days and deliberates validly when a majority of its members is present and all three regional councils
are represented. -/
def cnQuorum (present : Nat) (represented : Region → Bool) : Prop :=
  2 * present > cnSize ∧ represented .norte = true ∧ represented .centro = true ∧
    represented .sul = true

theorem cn_quorum_conditions_independent :
    ¬ cnQuorum 5 (fun r => r != .sul) ∧ ¬ cnQuorum 3 (fun _ => true) ∧ cnQuorum 5 (fun _ => true) := by
  unfold cnQuorum cnSize; decide

end Law.Acts.Lei_117_2015.P022
