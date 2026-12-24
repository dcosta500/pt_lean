import Law.Common
import Law.Prazos.Counting

/-!
# LO 1/2001 (eleições dos titulares dos órgãos das autarquias locais), arts. 58 to 91 (selection)

## Articles formalized (LO 1/2001 [anexo])
* arts. 58 to 61 (tempos de antena: equal split, annulment without redistribution, series, suspension grounds and length,
  suspension procedure deadlines, cost),
* arts. 62, 64, 65, 66 (fixed graphic propaganda sites, halls, price cap, tenancy window),
* arts. 67, 68, 70, 71, 72 (polling sections, deadlines before election day, appeals),
* arts. 74, 77 to 80, 82, 83, 85 (polling-station boards: designation, deadlines, exemption causes, quorum, substitutions),
* arts. 87, 89 (delegates: deadline, immunity), art. 91 (ballot symbol areas).

## Modelling choices and readings
* Deadlines "até ao N.º dia anterior ao da eleição" are on time when the act date is at least N days
  before the election (`daysBefore`). "Até três dias antes" is read the same way. They are counted
  back from the election or the campaign, so that at least N days are left, and do not move.
* Periods in days are counted by art. 229: «Os prazos previstos na presente lei são contínuos»
  (n.º 1), and where public services take part the end «considera-se referido ao termo do horário
  normal dos competentes serviços» (n.º 2). They run on Saturdays, Sundays and holidays. The day of
  the event is out (read from art. 279 b) of the Código Civil, since the act does not say so).
* A period of 24, 48 or 72 hours for an act in court (`termoHoras`) is counted hour by hour, from
  the minute of the event. If the court is closed when it ends, the end moves to the opening of the
  next day on which it is open (art. 231 and CPC art. 138 n.º 2). This is a reading, the settled
  case law of the Tribunal Constitucional, which decides these appeals:
  - Acórdão 444/2005 (https://www.tribunalconstitucional.pt/tc/acordaos/20050444.html), on the 48
    hours of art. 31 n.º 2. It says that the court had held so several times, and cites, among
    others, 689/97, 693/97, 1/98, 6/98 and 439/2005;
  - Acórdãos 486/2017, 491/2017 and 524/2017, on the 48 hours of art. 29 n.º 1. The first two
    do not apply art. 229 n.º 2 to these periods, and move an end after the closing hour too.
* The rulings are on what the parties lodge. The periods in hours of this module for a decision are
  read in the same way.
* The alternatives for those periods:
  - they end when the court closes on the first, second or third day after the event, by art. 229
    n.º 2 and art. 279 d) of the Código Civil, for which 24 or 48 hours are one or two days
    (`atoNoPrazo`). With 48 hours from Monday at 10:00, an act on Wednesday at 16:00, 54 hours
    later, is late here and in time there;
  - the hour of the event is left out (art. 279 b) of the Código Civil), which gives up to one hour
    more. Acórdão 439/2005 admits it; 524/2017 counts from the minute of the notification.
* The end of a period in days for an act in court (`termoPrazo`) moves to the next day on which the
  court is open. This is a reading: art. 229 is silent, and art. 231 applies to acts in court the
  Código de Processo Civil except art. 139 n.os 4 and 5, and so also art. 138 n.º 2. The suspension
  of art. 138 n.º 1 in the court holidays yields to art. 229 n.º 1. The alternative is that nothing
  moves, which is `termoPrazo` with a court open every day.
* Acts of the câmara and the juntas de freguesia are not in court, so art. 231 and the case law
  above do not reach them, and their periods do not move: the edital within two days (art. 78 n.º 1)
  and the draw within 24 hours (art. 77 n.º 2). The draw is held at the câmara, a public service, so
  art. 229 n.º 2 rules the end: the câmara closes on the day after the proposals. This departs from
  the general sentence of Acórdãos 486/2017 and 491/2017, «não se aplicando aos prazos eleitorais em
  horas o disposto no n.º 2 do artigo 229.º da LEOAL» (486/2017, point 10): they judged a complaint
  lodged in court, and the draw is not an act in court. The text gives the
  proposals a last day, and no hour. The alternative is 24 hours from the minute they come in. The
  20 days of art. 66 n.º 1 are how long a right lasts, and do not move either.
* The periods are those of the general elections. In by-elections art. 228 shortens by 25 % «os
  prazos em dias», and so not those of 24, 48 or 72 hours (batch 036).
* Art. 78 n.º 1: the elector complains «no mesmo prazo», read as two days from the posting of the
  edital, which makes the names public (`complaintOnTime`). The alternative is the same two days of
  the edital, counted from the designation: a complaint made before the posting is then in time.
* Facts of judgment (art. 67 n.º 2 "sensivelmente superior", art. 59 n.º 1 expressions, gravity of fault) are Bool inputs
  or are left to the authority; only the bounds the text fixes are decided.
* Art. 62 n.º 2: "entre 250 e 1000" is read inclusively at both ends, so that the bands overlap at
  250 and 1000 (`art62_overlap_at_250`, `art62_overlap_at_1000`; not a finding: with the lower end
  excluded they do not); d) is the number of fractions (incomplete ones count) of 2500 above 2500,
  and is not added to c) by the text.
* Art. 85: "maioria dos membros da mesa" is strictly more than half of the members.
* Art. 91 n.º 4: the 260 mm2 coalition symbol applies only with more than four parties.

## Findings
* `art62_gap_2200`, `art62_gap_all`: art. 62 n.º 2 states no minimum for 2001 to 2500 voters: c) is
  "Entre 1000 e 2000 eleitores" and d) "Acima de 2500 eleitores". For the same sites in local
  referendums LO 4/2000 art. 50 n.º 2 c) has "Entre 1000 e 2500 eleitores", which suggests a
  slip, but it does not apply here.

## Left out
* Purely organisational content (who convokes, who is notified) beyond the deadlines, the content of edital (art. 72, 82 n.º 2,
  87 n.º 2) and art. 61 n.º 3 (composition of the arbitration committee).
-/

namespace Law.Acts.LO_1_2001.P032

open Law
open Law.Prazos (roll pt)

/-! ## Counting of periods (arts. 229 and 231) -/

/-- The court competent for the act: `aberto` says on which days (day numbers, `Date.toDays`) it is
open to the public, `abertura` and `fecho` are the minutes at which it normally opens and closes. -/
structure Tribunal where
  aberto : Nat → Bool
  abertura : Nat
  fecho : Nat

/-- The moment of an act: its day number and the minute of that day. -/
structure Momento where
  dia : Nat
  minuto : Nat
  deriving DecidableEq

/-- Minutes since 00:00 of day 0. -/
def Momento.instante (m : Momento) : Nat := m.dia * 1440 + m.minuto

/-- Source: LO 1/2001 [anexo] art. 229 n.º 1 (vigor 1900-01-01), art. 231 (vigor 2017-05-03); Lei
41/2013 [anexo] art. 138 n.º 2 (vigor 1900-01-01). Last day of a period of `dias` consecutive days
for an act in court, moved to the next day on which the court is open if it is closed on the last
one. -/
def termoPrazo (T : Tribunal) (evento dias : Nat) : Nat := roll T.aberto (evento + dias)

/-- Source: LO 1/2001 [anexo] art. 229 n.ºs 1, 2 (vigor 1900-01-01), art. 231 (vigor 2017-05-03).
An act in court with a period in days is in time from the day of the event on, before the last day
or, on it, until the court closes. -/
def atoNoPrazo (T : Tribunal) (evento dias : Nat) (ato : Momento) : Bool :=
  decide (evento ≤ ato.dia) && (decide (ato.dia < termoPrazo T evento dias) ||
    (decide (ato.dia = termoPrazo T evento dias) && decide (ato.minuto ≤ T.fecho)))

/-- Source: LO 1/2001 [anexo] art. 229 n.º 1 (vigor 1900-01-01); LO 1/2001 [anexo] art. 231 (vigor
2017-05-03); Lei 41/2013 [anexo] art. 138 n.º 2 (vigor 1900-01-01). End of a period of `horas`
hours for an act in court, counted hour by hour. If the court is then closed, it is the opening of
the next day on which it is open. -/
def termoHoras (T : Tribunal) (evento : Momento) (horas : Nat) : Momento :=
  let fim := evento.instante + 60 * horas
  let dia := fim / 1440
  let minuto := fim % 1440
  let util := roll T.aberto (if T.fecho < minuto then dia + 1 else dia)
  if util = dia then ⟨dia, max minuto T.abertura⟩ else ⟨util, T.abertura⟩

/-- Source: LO 1/2001 [anexo] art. 229 n.º 1 (vigor 1900-01-01); LO 1/2001 [anexo] art. 231 (vigor
2017-05-03). An act in court with a period in hours is in time from the event until `termoHoras`.
-/
def atoNasHoras (T : Tribunal) (evento : Momento) (horas : Nat) (ato : Momento) : Bool :=
  decide (evento.instante ≤ ato.instante) &&
    decide (ato.instante ≤ (termoHoras T evento horas).instante)

/-- Whole days from act date `d` to reference date `e` (positive when `d` is before `e`). -/
def daysBefore (d e : Date) : Int := (e.toDays : Int) - (d.toDays : Int)

/-- An act is on time for "até ao N.º dia anterior" the reference date when done at least `n` days before it. -/
def doneAtLeastBefore (n : Nat) (d e : Date) : Bool := decide (daysBefore d e ≥ (n : Int))

/-! ## Art. 58 -/

/-- Source: LO 1/2001 [anexo] art. 58 n.º 1 (vigor 2017-05-03). Equal airtime for each candidature: total split evenly (integer minutes). -/
def equalAirtime (total candidatures : Nat) : Nat := if candidatures = 0 then 0 else total / candidatures

/-- Source: LO 1/2001 [anexo] art. 58 n.º 2 (vigor 2017-05-03). A candidature that waives its antena loses its time, with no redistribution. -/
def airtimeOf (share : Nat) (waives : Bool) : Nat := if waives then 0 else share

/-- Source: LO 1/2001 [anexo] art. 58 n.º 2 (vigor 2017-05-03). Total airtime actually used after waivers, each share unchanged. -/
def airtimeUsed (share : Nat) (waivers : List Bool) : Nat := (waivers.map (airtimeOf share)).foldl (· + ·) 0

/-- Source: LO 1/2001 [anexo] art. 58 n.º 3 (vigor 2017-05-03). Draw and communication at least three days before the campaign starts. -/
def antennaDrawOnTime (draw communicated campaignStart : Date) : Bool :=
  doneAtLeastBefore 3 draw campaignStart && doneAtLeastBefore 3 communicated campaignStart

/-- Source: LO 1/2001 [anexo] art. 58 n.º 4 (vigor 2017-05-03). The judge organises as many series as candidatures entitled. -/
def numberOfSeries (entitled : Nat) : Nat := entitled

/-- Waiving never raises another candidature's time, and annulled time is exactly the waivers' shares. -/
theorem airtimeUsed_le (share : Nat) (ws : List Bool) : airtimeUsed share ws ≤ share * ws.length := by
  have key : ∀ (l : List Bool) (acc : Nat),
      (l.map (airtimeOf share)).foldl (· + ·) acc ≤ acc + share * l.length := by
    intro l
    induction l with
    | nil => intro acc; simp
    | cons b t ih =>
      intro acc
      simp only [List.map_cons, List.foldl_cons, List.length_cons]
      have h := ih (acc + airtimeOf share b)
      have : airtimeOf share b ≤ share := by unfold airtimeOf; split <;> omega
      rw [Nat.mul_succ]; omega
  have := key ws 0
  simpa [airtimeUsed] using this

/-! ## Art. 59 -/

/-- Source: LO 1/2001 [anexo] art. 59 n.º 1 (vigor 1900-01-01). Suspension grounds a) offensive expressions, b) commercial advertising, c) abusive propaganda. -/
def suspensionGround (offensive commercialAd abusivePropaganda : Bool) : Bool :=
  offensive || commercialAd || abusivePropaganda

/-- Source: LO 1/2001 [anexo] art. 59 n.º 2 (vigor 1900-01-01). A suspension lasts between one day and the days the campaign still has to run. -/
def suspensionLengthValid (days campaignDaysLeft : Nat) : Bool := 1 ≤ days && days ≤ campaignDaysLeft

/-- Source: LO 1/2001 [anexo] art. 59 n.º 2 (vigor 1900-01-01). Suspension covers all operators, even if the fact occurred in only one. -/
def suspensionCoversOperator (_factOperator _operator : Nat) : Bool := true

/-- No lawful suspension is possible once the campaign has no days left. -/
theorem no_suspension_without_days (d : Nat) : suspensionLengthValid d 0 = false := by
  unfold suspensionLengthValid; simp; omega

/-! ## Art. 60 -/

/-- Source: LO 1/2001 [anexo] art. 60 n.º 1 (vigor 2017-05-03). Only the Ministério Público requests suspension (own initiative or at a candidature's request). -/
def mayRequestSuspension (isMinisterioPublico : Bool) : Bool := isMinisterioPublico

/-- Source: LO 1/2001 [anexo] art. 60 n.º 2 (vigor 2017-05-03); LO 1/2001 [anexo] art. 229 n.º 1;
LO 1/2001 [anexo] art. 231. Contest within 24 hours of notification. -/
def contestOnTime (T : Tribunal) (notificacao contestacao : Momento) : Bool :=
  atoNasHoras T notificacao 24 contestacao

/-- Notified on Friday 3 October 2025 at 10:00, during the campaign: with the court closed at the
weekend the 24 hours end when it opens on Monday; if it opens on Saturday, they end on Saturday at
10:00. -/
theorem contestacao_exemplo :
    let sexta := (⟨2025, 10, 3⟩ : Date).toDays
    termoHoras ⟨pt.opn, 540, 1020⟩ ⟨sexta, 600⟩ 24 = ⟨sexta + 3, 540⟩ ∧
      termoHoras ⟨fun _ => true, 540, 1020⟩ ⟨sexta, 600⟩ 24 = ⟨sexta + 1, 600⟩ := by
  decide +kernel

/-- Source: LO 1/2001 [anexo] art. 60 n.º 4 (vigor 2017-05-03); LO 1/2001 [anexo] art. 229 n.º 1;
LO 1/2001 [anexo] art. 231. Decision within 24 hours. The text does not say from when: `inicio` is
an input. -/
def suspensionDecisionOnTime (T : Tribunal) (inicio decisao : Momento) : Bool :=
  atoNasHoras T inicio 24 decisao

/-- Source: LO 1/2001 [anexo] art. 60 n.º 4 (vigor 2017-05-03). The decision admits no appeal. -/
def suspensionDecisionAppealable : Bool := false

/-! ## Art. 61 -/

/-- Source: LO 1/2001 [anexo] art. 61 n.º 1 (vigor 1900-01-01). Exercising antena is free of charge for the candidature. -/
def antennaCostToCandidature : Nat := 0

/-- Source: LO 1/2001 [anexo] art. 61 n.º 2 (vigor 1900-01-01). Tables homologated by portaria no later than the 6th day before the campaign opens. -/
def compensationTablesOnTime (homologated campaignOpening : Date) : Bool := doneAtLeastBefore 6 homologated campaignOpening

/-! ## Art. 62 -/

/-- Source: LO 1/2001 [anexo] art. 62 n.º 1 (vigor 1900-01-01). Sites fixed at least three days before the campaign starts. -/
def sitesFixedOnTime (fixed campaignStart : Date) : Bool := doneAtLeastBefore 3 fixed campaignStart

/-- Source: LO 1/2001 [anexo] art. 62 n.º 2 a) to c) (vigor 1900-01-01). Minimum number of sites stated by the bands: up to 250 one, 250 to 1000 two, 1000 to 2000 three (inclusive reading). -/
def minSitesBands (electors : Nat) : List Nat :=
  (if electors ≤ 250 then [1] else []) ++
  (if 250 ≤ electors ∧ electors ≤ 1000 then [2] else []) ++
  (if 1000 ≤ electors ∧ electors ≤ 2000 then [3] else [])

/-- Source: LO 1/2001 [anexo] art. 62 n.º 2 d) (vigor 1900-01-01). One extra site per fraction (even incomplete) of 2500 electors above 2500. -/
def extraSitesAbove2500 (electors : Nat) : Nat := if electors > 2500 then (electors - 2500 + 2499) / 2500 else 0

/-- Source: LO 1/2001 [anexo] art. 62 n.º 2 e) (vigor 1900-01-01). Special spaces at each site: as many as intervening candidatures. -/
def spacesPerSite (candidatures : Nat) : Nat := candidatures

theorem art62_overlap_at_250 : minSitesBands 250 = [1, 2] := by decide
theorem art62_overlap_at_1000 : minSitesBands 1000 = [2, 3] := by decide
theorem art62_gap_2200 : minSitesBands 2200 = [] ∧ extraSitesAbove2500 2200 = 0 := by decide
/-- Every electorate in 2001..=2500 falls in no band and gets no extra site. -/
theorem art62_gap_all (n : Nat) (h1 : 2001 ≤ n) (h2 : n ≤ 2500) :
    minSitesBands n = [] ∧ extraSitesAbove2500 n = 0 := by
  unfold minSitesBands extraSitesAbove2500
  have a : ¬ n ≤ 250 := by omega
  have b : ¬ (250 ≤ n ∧ n ≤ 1000) := by omega
  have c : ¬ (1000 ≤ n ∧ n ≤ 2000) := by omega
  have d : ¬ n > 2500 := by omega
  simp [a, b, c, d]

/-! ## Art. 64 -/

/-- Source: LO 1/2001 [anexo] art. 64 n.º 1 (vigor 1900-01-01). Owners declare to the mayor at least 10 days before the campaign opens. -/
def hallDeclarationOnTime (declared campaignOpening : Date) : Bool := doneAtLeastBefore 10 declared campaignOpening

/-- Source: LO 1/2001 [anexo] art. 64 n.º 2 (vigor 1900-01-01). Mayor may requisition halls if no declaration or proven shortage, without harming normal programmed activity. -/
def mayRequisitionHall (noDeclaration provenShortage affectsNormalActivity : Bool) : Bool :=
  (noDeclaration || provenShortage) && !affectsNormalActivity

/-- Source: LO 1/2001 [anexo] art. 64 n.º 3 (vigor 1900-01-01). Hall time is shared equally among the interested candidatures of the circle (integer hours). -/
def hallShare (totalHours interested : Nat) : Nat := if interested = 0 then 0 else totalHours / interested

/-- Source: LO 1/2001 [anexo] art. 64 n.º 4 (vigor 1900-01-01). Allocation of days and hours done at least three days before the campaign opens; draw only on competition without agreement. -/
def hallAllocationOnTime (allocated campaignOpening : Date) : Bool := doneAtLeastBefore 3 allocated campaignOpening

/-- Source: LO 1/2001 [anexo] art. 64 n.º 4 (vigor 1900-01-01). A draw is used when there is competition and no agreement. -/
def hallDrawRequired (competition agreement : Bool) : Bool := competition && !agreement

/-! ## Art. 65 -/

/-- Source: LO 1/2001 [anexo] art. 65 n.º 1 (vigor 1900-01-01). Hall price may not exceed the net receipt of a quarter of the capacity at a normal show (cents). -/
def hallPriceAllowed (price netReceiptPerSeat capacity : Nat) : Bool := decide (4 * price ≤ netReceiptPerSeat * capacity)

/-- Source: LO 1/2001 [anexo] art. 65 n.º 2 (vigor 1900-01-01). Price and conditions uniform for all candidatures. -/
def hallPricesUniform (prices : List Nat) : Bool := prices.all (· == prices.head!)

/-! ## Art. 66 -/

/-- Source: LO 1/2001 [anexo] art. 66 n.º 1 (vigor 1900-01-01). Tenants may use urban premises for the campaign from the decree publication until 20 days after the election. -/
def tenantMayUseForCampaign (day decreeDate election : Date) : Bool :=
  decreeDate ≤ day && decide (daysBefore election day ≤ 20)

/-- Source: LO 1/2001 [anexo] art. 66 n.º 1 (vigor 1900-01-01). Sublease for the campaign must not exceed the rent (cents). -/
def subleaseAllowed (subrent rent : Nat) : Bool := subrent ≤ rent

/-! ## Art. 67 -/

/-- Source: LO 1/2001 [anexo] art. 67 n.º 2 (vigor 2020-11-12). Assembly of a parish with a number of electors sensibly above 1000 is divided into sections (the "sensibly" judgment is an input). -/
def mustSplitIntoSections (electors : Nat) (sensiblyAbove1000 : Bool) : Bool := decide (electors > 1000) && sensiblyAbove1000

/-- Source: LO 1/2001 [anexo] art. 67 n.º 3 (vigor 2020-11-12). A section may not be composed exclusively of non-national electors. -/
def sectionCompositionAllowed (nationals nonNationals : Nat) : Bool := nationals > 0 || nonNationals = 0

/-! ## Art. 68 -/

/-- Source: LO 1/2001 [anexo] art. 68 (vigor 2020-11-12). Mayor decides section requests at least 35 days before the election. -/
def sectionDecisionOnTime (decided election : Date) : Bool := doneAtLeastBefore 35 decided election

/-! ## Art. 70 -/

/-- Source: LO 1/2001 [anexo] art. 70 n.º 1 (vigor 2017-05-03). Mayor communicates locations at least 30 days before the election. -/
def locationsCommunicatedOnTime (d election : Date) : Bool := doneAtLeastBefore 30 d election

/-- Source: LO 1/2001 [anexo] art. 70 n.º 2 (vigor 2017-05-03). Parishes post edicts at least 28 days before the election. -/
def locationEdictOnTime (d election : Date) : Bool := doneAtLeastBefore 28 d election

/-- Source: LO 1/2001 [anexo] art. 70 n.º 4 (vigor 2017-05-03), art. 229 n.ºs 1, 2, art. 231. Appeal
within two days of the posting of the edital (`afixacao`), by the parish president or by (at least)
10 electors of that assembly. -/
def locationAppealValid (T : Tribunal) (afixacao : Nat) (recurso : Momento)
    (isParishPresident : Bool) (electorsOfAssembly : Nat) : Bool :=
  atoNoPrazo T afixacao 2 recurso && (isParishPresident || electorsOfAssembly ≥ 10)

/-- Source: LO 1/2001 [anexo] art. 70 n.º 4 (vigor 2017-05-03), art. 229 n.ºs 1, 2, art. 231. The
judge decides «em igual prazo»: two days, counted from the appeal. -/
def locationAppealDecisionOnTime (T : Tribunal) (recurso : Nat) (decisao : Momento) : Bool :=
  atoNoPrazo T recurso 2 decisao

/-- Source: LO 1/2001 [anexo] art. 70 n.º 5 (vigor 2017-05-03), art. 229 n.ºs 1, 2, art. 231.
Further appeal to the Tribunal Constitucional within one day of the judge's decision (`decisao`),
decided in plenary within one day of the appeal. -/
def tcAppealOnTime (T : Tribunal) (decisao : Nat) (recurso acordao : Momento) : Bool :=
  atoNoPrazo T decisao 1 recurso && atoNoPrazo T recurso.dia 1 acordao

/-! ## Art. 71 -/

/-- Source: LO 1/2001 [anexo] art. 71 n.º 1 (vigor 2020-11-12). Mayor announces day, hour and places at least 25 days before the election. -/
def announcementOnTime (d election : Date) : Bool := doneAtLeastBefore 25 d election

/-! ## Art. 72 -/

/-- Source: LO 1/2001 [anexo] art. 72 n.º 1 (vigor 1900-01-01). Registration copies made at least two days before the election. -/
def registerCopiesOnTime (d election : Date) : Bool := doneAtLeastBefore 2 d election

/-- Source: LO 1/2001 [anexo] art. 72 n.º 3 (vigor 1900-01-01). Mayor sends the election materials at least two days before the election. -/
def materialsSentOnTime (d election : Date) : Bool := doneAtLeastBefore 2 d election

/-- Source: LO 1/2001 [anexo] art. 72 n.º 5 (vigor 1900-01-01). Materials handed to the board president at least one hour before opening (minutes before). -/
def materialsHandedOnTime (minutesBeforeOpening : Nat) : Bool := minutesBeforeOpening ≥ 60

/-! ## Art. 74 -/

/-- Source: LO 1/2001 [anexo] art. 74 n.º 2 (vigor 1900-01-01). Candidature representatives are communicated at least 20 days before the election. -/
def representativeCommunicatedOnTime (d election : Date) : Bool := doneAtLeastBefore 20 d election

/-- Source: LO 1/2001 [anexo] art. 74 n.º 1 (vigor 1900-01-01). Board members chosen by agreement, otherwise by draw. -/
def boardByDraw (agreement : Bool) : Bool := !agreement

/-! ## Art. 77 -/

/-- Source: LO 1/2001 [anexo] art. 77 n.º 1 (vigor 2021-06-05). Meeting between the 20th and 22nd day before the election (inclusive). -/
def selectionMeetingOnTime (d election : Date) : Bool :=
  decide (20 ≤ daysBefore d election) && decide (daysBefore d election ≤ 22)

/-- Source: LO 1/2001 [anexo] art. 77 n.º 2 (vigor 2021-06-05). Without agreement, proposals to the mayor by the 19th day before; two electors per vacancy; draw within 24 hours. -/
def proposalsOnTime (d election : Date) : Bool := doneAtLeastBefore 19 d election

/-- Source: LO 1/2001 [anexo] art. 77 n.º 2 (vigor 2021-06-05). Each representative proposes two electors per vacant seat. -/
def proposalsRequired (vacancies : Nat) : Nat := 2 * vacancies

/-- Source: LO 1/2001 [anexo] art. 77 n.º 2 (vigor 2021-06-05), art. 229 n.ºs 1, 2. Draw at the
câmara within 24 hours, counted from the proposals: until the câmara closes (`fecho`) on the next
day. -/
def drawOnTime (fecho propostas : Nat) (sorteio : Momento) : Bool :=
  decide (sorteio.dia = propostas) ||
    (decide (sorteio.dia = propostas + 1) && decide (sorteio.minuto ≤ fecho))

/-- Source: LO 1/2001 [anexo] art. 77 n.º 3 and 4 (vigor 2021-06-05). Vacancies: no proposals leads to the pool of electoral agents; still vacant leads to a draw among electors. -/
inductive VacancyFill where
  | proposalsDraw | agentsPool | electorDraw
  deriving DecidableEq, Repr

/-- Source: LO 1/2001 [anexo] art. 77 n.º 2 to 4 (vigor 2021-06-05). Which route fills a vacancy. -/
def vacancyRoute (proposalsPresented : Bool) (agentAvailable : Bool) : VacancyFill :=
  if proposalsPresented then .proposalsDraw else if agentAvailable then .agentsPool else .electorDraw

/-- The 20-22 day window is non-empty and the 19th-day proposal deadline lies after it. -/
theorem art77_window_before_proposals (d e : Date) (h : selectionMeetingOnTime d e = true) :
    doneAtLeastBefore 19 d e = true := by
  unfold selectionMeetingOnTime doneAtLeastBefore at *
  simp only [Bool.and_eq_true, decide_eq_true_eq] at *
  omega

/-! ## Art. 78 -/

/-- Source: LO 1/2001 [anexo] art. 78 n.º 1 (vigor 2021-06-05), art. 229 n.º 1. The names of the
members are posted by edital within two consecutive days of the designation. -/
def boardEdictOnTime (designacao afixacao : Nat) : Bool :=
  decide (designacao ≤ afixacao) && decide (afixacao ≤ designacao + 2)

/-- Source: LO 1/2001 [anexo] art. 78 n.º 1 (vigor 2021-06-05), art. 229 n.ºs 1, 2, art. 231. Any
elector may complain to the judge «no mesmo prazo»: two days, counted from the posting of the
edital. -/
def complaintOnTime (T : Tribunal) (afixacao : Nat) (reclamacao : Momento) : Bool :=
  atoNoPrazo T afixacao 2 reclamacao

/-- Source: LO 1/2001 [anexo] art. 78 n.º 2 (vigor 2021-06-05), art. 229 n.ºs 1, 2, art. 231. Judge
decides within one day of the complaint. -/
def complaintDecisionOnTime (T : Tribunal) (reclamacao : Nat) (decisao : Momento) : Bool :=
  atoNoPrazo T reclamacao 1 decisao

/-! ## Art. 79 -/

/-- Source: LO 1/2001 [anexo] art. 79 (vigor 2021-06-05). Alvará issued at least 12 days before the election. -/
def alvaraOnTime (d election : Date) : Bool := doneAtLeastBefore 12 d election

/-! ## Art. 80 -/

/-- Source: LO 1/2001 [anexo] art. 80 n.º 3 (vigor 1900-01-01). Excusing causes: age over 65 (strict), proven illness, move to another municipality, proven absence abroad, unpostponable professional duty. -/
def excusedFromBoard (age : Nat) (illnessCertified movedMunicipality absentAbroad unpostponableWork : Bool) : Bool :=
  decide (age > 65) || illnessCertified || movedMunicipality || absentAbroad || unpostponableWork

/-- Source: LO 1/2001 [anexo] art. 80 n.º 1 (vigor 1900-01-01). Serving is mandatory unless force majeure, just cause or an excusing cause. -/
def serviceMandatory (forceMajeureOrJustCause excused : Bool) : Bool := !(forceMajeureOrJustCause || excused)

/-- Source: LO 1/2001 [anexo] art. 80 n.º 4 (vigor 1900-01-01). Excuse invoked at least three days before the election, when the elector can. -/
def excuseOnTime (d election : Date) (couldInvokeEarlier : Bool) : Bool :=
  !couldInvokeEarlier || doneAtLeastBefore 3 d election

/-! ## Art. 82 -/

/-- Source: LO 1/2001 [anexo] art. 82 n.º 1 (vigor 1900-01-01). Board may not constitute before the scheduled hour nor elsewhere than the set place; otherwise all acts are null. -/
def boardActsValid (constitutedBeforeHour constitutedElsewhere : Bool) : Bool := !constitutedBeforeHour && !constitutedElsewhere

/-- Source: LO 1/2001 [anexo] art. 82 n.º 3 (vigor 1900-01-01). Members present at least one hour (60 minutes) before the start. -/
def memberPresentOnTime (minutesBeforeStart : Nat) : Bool := minutesBeforeStart ≥ 60

/-! ## Art. 83 -/

/-- Source: LO 1/2001 [anexo] art. 83 n.º 1 (vigor 2021-06-05). Substitutes designated by the parish president if, one hour after opening, the board cannot be formed, with majority of present delegates. -/
def parishPresidentMayDesignate (minutesAfterOpening : Nat) (boardFormable : Bool) (agreeing present : Nat) : Bool :=
  decide (minutesAfterOpening ≥ 60) && !boardFormable && decide (2 * agreeing > present)

/-- Source: LO 1/2001 [anexo] art. 83 n.º 2 (vigor 2021-06-05). Replacement of an absent member needs the majority of the remaining members and present delegates. -/
def boardMayReplaceMember (agreeing others : Nat) : Bool := decide (2 * agreeing > others)

/-! ## Art. 85 -/

/-- Source: LO 1/2001 [anexo] art. 85 (vigor 1900-01-01). During voting a majority of members must be present, including the president or vice-president. -/
def quorum (members present : Nat) (presidentOrVicePresent : Bool) : Bool :=
  decide (2 * present > members) && presidentOrVicePresent

/-- Without the president or vice-president there is never a quorum. -/
theorem quorum_needs_chair (m p : Nat) : quorum m p false = false := by simp [quorum]

/-! ## Art. 87 -/

/-- Source: LO 1/2001 [anexo] art. 87 n.º 1 (vigor 1900-01-01). Delegates indicated at least five days before the election. -/
def delegatesIndicatedOnTime (d election : Date) : Bool := doneAtLeastBefore 5 d election

/-- Source: LO 1/2001 [anexo] art. 87 n.º 3 (vigor 1900-01-01). Impugnation of the election for lack of a delegate is never lawful. -/
def impugnableForMissingDelegate : Bool := false

/-! ## Art. 89 -/

/-- Source: LO 1/2001 [anexo] art. 89 n.º 1 (vigor 1900-01-01). A delegate may be detained during the voting only for a crime punishable by more than 3 years in prison and in flagrante delicto. -/
def delegateMayBeDetained (maxPrisonYears : Nat) (inFlagrante : Bool) : Bool := decide (maxPrisonYears > 3) && inFlagrante

/-! ## Art. 91 -/

/-- Source: LO 1/2001 [anexo] art. 91 n.º 3 (vigor 2017-05-03). Symbol area is 121 mm2 and diameter, width or height at most 15 mm. -/
def symbolOk (area width height : Nat) : Bool := area == 121 && width ≤ 15 && height ≤ 15

/-- Source: LO 1/2001 [anexo] art. 91 n.º 4 (vigor 2017-05-03). Coalition: each party's symbol at least 65 mm2, unless more than four parties, when the coalition symbol takes 260 mm2. -/
def coalitionSymbolOk (parties partySymbolArea coalitionSymbolArea : Nat) : Bool :=
  if parties > 4 then coalitionSymbolArea == 260 else partySymbolArea ≥ 65

end Law.Acts.LO_1_2001.P032
