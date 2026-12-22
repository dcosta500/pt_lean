import Law.Common

/-!
# LO 4/2000 (local referendum): polling-station propaganda, press duties, general count timetable,
# acta and certificates, travel allowances, accessory penalty, coima competence and proceeds, TC register

## Articles formalized (LO 4/2000 [corpo], text from `data/dre.sqlite3`)
* art. 123 (propaganda ban inside polling stations and up to 500 m; symbols count as propaganda)
  → `prohibited123`;
* art. 125 (journalists at polling stations) → `forbidden125`;
* art. 139 (documents to the general-count president within 24 hours) → `lawful139`;
* art. 142 (constitution by the antevéspera, designations 3 days before, start at 9h of the 2nd day,
  start after postponement / nullity) → `constituteDeadline`, `designationDeadline`, `startHour`,
  `start142n4`;
* art. 144 (count on the elements received; new meeting within 48 hours) → `resumeDeadlineHour`;
* art. 146 (acta; two copies to the CNE within 2 days of the end of the count) → `actaToCneDeadline`;
* art. 149 (certificates / photocopies of the acta within 3 days) → `certEntitled`, `certDeadline`;
* art. 162 (travel of persons outside the Public Administration; allowance at the reference grade)
  → `allowance162`;
* art. 169 (accessory suspension of political rights, 6 months – 5 years) → `suspensionInFrame`;
* art. 202 (who applies the coimas, and the appeal) → `competent202`, `appeal202`;
* art. 203 (60 % State / 40 % local authority) → `stateShare`, `localShare`;
* art. 225 (TC register: date notified within 5 days of fixing; CNE map within art. 147 n.º 2's
  8 days) → `dateNoticeDeadline`, `mapToTcDeadline`.

## Modelling choices and readings
* Days are `Nat` day numbers; `R` is the referendum day. Hours are `24 · day + hour`.
  "Nas vinte e quatro horas seguintes à votação" (art. 139) is read as: dispatched by day `R + 1`.
* Art. 145 n.º 1 (proclamation "até ao 4.º dia posterior ao da votação") is restated locally to place
  the art. 144 n.º 2 resumed meeting in the timetable (`resume_fits_proclamation`).
* Art. 149 n.º 2 and art. 147 n.º 2 give no starting event for their periods; the request (149) and an
  unspecified trigger parameter (147 / 225 n.º 3) are used.
* Art. 202: a contra-ordenação by an eleito local *outside* his functions falls in n.º 2 (presidente
  da junta), only "no exercício das suas funções" goes to n.º 3.
* Art. 203: integer cents; the State gets ⌊60 %⌋ and the local authority the remainder.
* Art. 162 n.º 2: the daily rate of "técnico superior de 1.ª classe, 1.º escalão" is a parameter.

## Findings
* `start142n4_ne_meet150`: depends on the reading. After a postponed or annulled vote, art. 142
  n.º 4 has the general-count assembly start «no 2.º dia seguinte ao da votação, para completar as
  operações de apuramento», and art. 150 n.os 1 and 3 have it meet «no dia subsequente à
  realização dessa votação». If both are about the same meeting and count from the postponed or
  repeated vote, held on day `p`, they give two dates that never coincide, `p + 2` and `p + 1`.
  There is no conflict if art. 150, «Regras especiais de apuramento», prevails as the special
  rule, or if art. 142 n.º 4 counts from the day of the referendum, in which case it repeats n.º 3
  (`start142n4_readingR_eq_n3`) and art. 150, which speaks of the «apuramento entretanto
  realizado», governs the later meeting. The national law has the same two rules: Lei 15-A/1998
  art. 156 n.º 2 («no 2.º dia seguinte ao da votação», for the intermediate count and, by
  art. 168, for the general one) and art. 171 n.º 2, also «Regras especiais de apuramento» («no
  dia seguinte ao da votação»).

## Notes (not findings)
* Art. 142 n.º 2 says "três dias antes das eleições": a carry-over from electoral law; read as the
  referendum day. Its cross-reference ("alínea c) do n.º 1 do artigo anterior") correctly points to
  art. 141 n.º 1 c) (mathematics graduates designated by the direcção escolar).
* `designation_before_constitution`: the 3-day designation deadline precedes the 2-day constitution
  deadline, so the two are coherent.
* `resume_fits_proclamation`: the 48-hour resumed meeting (art. 144 n.º 2) ends at the latest at
  9h of `R + 4`, 15 hours before the end of art. 145's proclamation day.
* The radius of 500 m is the same in arts. 123, 125 b) and 177 n.º 2 (`same_radius`).
* Art. 202 n.º 2: a presidente da junta whose own non-functional contra-ordenação was committed in
  his freguesia is the competent authority; impediment rules outside this act would have to resolve it.
* Art. 162 n.º 1 only refers to the civil-servant travel regime (not modelled beyond eligibility).

## Left out
* Art. 225 n.º 1 (the TC keeps a register) and art. 146 n.º 1 (an acta is drawn up) carry no
  decidable condition beyond the deadlines formalized.
-/

namespace Law.Acts.LO_4_2000.P014

/-! ## Art. 123: propaganda at polling stations -/

/-- An act near a polling station on voting day. -/
structure NearStation where
  /-- inside the assembleia de voto -/
  inside : Bool
  /-- distance in metres from the assembleia de voto (when outside) -/
  distanceM : Nat
  /-- the act is propaganda (judgment) -/
  isPropaganda : Bool
  /-- display of symbols, acronyms, signs, badges or stickers of parties, coalitions, citizens'
  groups, or representing positions on the referendum -/
  showsSymbols : Bool

/-- Radius of the protected zone, in metres.
Source: LO 4/2000 [corpo] art. 123 n.º 1 (vigor 1900-01-01) "dentro das assembleias de voto e fora delas até à distância de 500 m". -/
def radius123 : Nat := 500

/-- Source: LO 4/2000 [corpo] art. 123 n.ºs 1–2 (vigor 1900-01-01). Propaganda (including display of party/group/position symbols) inside or within 500 m is prohibited. -/
def prohibited123 (a : NearStation) : Bool :=
  (a.isPropaganda || a.showsSymbols) && (a.inside || decide (a.distanceM ≤ radius123))

/-- Displaying a symbol alone is enough, inside or within the radius. -/
theorem symbols_alone_prohibited (a : NearStation) (h : a.showsSymbols = true)
    (hz : a.inside = true ∨ a.distanceM ≤ 500) : prohibited123 a = true := by
  unfold prohibited123 radius123
  rcases hz with hz | hz <;> simp [h, hz]

/-- Moving closer never makes a prohibited act lawful. -/
theorem prohibited123_closer (a : NearStation) (d : Nat) (hd : d ≤ a.distanceM)
    (h : prohibited123 a = true) : prohibited123 { a with distanceM := d } = true := by
  unfold prohibited123 radius123 at *
  simp only [Bool.and_eq_true, Bool.or_eq_true, decide_eq_true_eq] at *
  obtain ⟨h1, h2⟩ := h
  refine ⟨h1, ?_⟩
  rcases h2 with h2 | h2
  · exact Or.inl h2
  · exact Or.inr (by omega)

/-! ## Art. 125: journalists at polling stations -/

/-- Conduct of a media professional who goes to a polling station in the exercise of functions. -/
structure PressConduct where
  /-- a) takes images or approaches the voting booths so as possibly to compromise secrecy -/
  imagesOrBoothCompromise : Bool
  /-- b) obtains other reporting elements that may compromise secrecy -/
  otherElementsCompromise : Bool
  inside : Bool
  distanceM : Nat
  /-- c) disturbs the act of voting in any way -/
  disturbs : Bool

/-- Source: LO 4/2000 [corpo] art. 125 b) (vigor 1900-01-01) "no seu exterior, até à distância de 500 m". -/
def radius125 : Nat := 500

/-- Source: LO 4/2000 [corpo] art. 125 a)–c) (vigor 1900-01-01). Forbidden conduct of media professionals at polling stations. -/
def forbidden125 (c : PressConduct) : Bool :=
  c.imagesOrBoothCompromise
  || (c.otherElementsCompromise && (c.inside || decide (c.distanceM ≤ radius125)))
  || c.disturbs

/-- Beyond 500 m outside, gathering "other elements" is not caught by b) (only a) or c) can apply). -/
theorem other_elements_beyond_radius (c : PressConduct) (h1 : c.inside = false)
    (h2 : 500 < c.distanceM) (ha : c.imagesOrBoothCompromise = false) (hc : c.disturbs = false) :
    forbidden125 c = false := by
  unfold forbidden125 radius125
  simp [h1, ha, hc]; omega

/-- Source: LO 4/2000 [corpo] art. 177 n.º 2 (vigor 1900-01-01) "fizer propaganda em assembleia de voto ou nas suas imediações até 500 m". Radius of the polling-day propaganda crime. -/
def radius177 : Nat := 500

theorem same_radius : radius123 = radius125 ∧ radius125 = radius177 := ⟨rfl, rfl⟩

/-! ## Art. 139: documents to the general count -/

inductive Delivery where
  | personalAgainstReceipt
  | registeredMail
  | other
  deriving DecidableEq, Repr

/-- Source: LO 4/2000 [corpo] art. 139 (vigor 1900-01-01) "Nas vinte e quatro horas seguintes à votação ... entregam pessoalmente, contra recibo, ou remetem, pelo seguro do correio". Mesa presidents dispatch actas, cadernos and documents by day R + 1, in person against receipt or by registered mail. -/
def lawful139 (R dispatchDay : Nat) (m : Delivery) : Bool :=
  decide (dispatchDay ≤ R + 1) && (m == .personalAgainstReceipt || m == .registeredMail)

/-! ## Art. 142: constitution and start of the general count -/

/-- Source: LO 4/2000 [corpo] art. 142 n.º 1 (vigor 1900-01-01) "constituída até à antevéspera do dia do referendo". Last day for the assembly to be constituted. -/
def constituteDeadline (R : Nat) : Nat := R - 2

/-- Source: LO 4/2000 [corpo] art. 142 n.º 2 (vigor 1900-01-01) "devem ser comunicadas ao presidente até três dias antes das eleições". Last day to communicate the art. 141 n.º 1 c) designations. -/
def designationDeadline (R : Nat) : Nat := R - 3

theorem designation_before_constitution (R : Nat) (h : 3 ≤ R) :
    designationDeadline R < constituteDeadline R := by
  unfold designationDeadline constituteDeadline; omega

/-- Source: LO 4/2000 [corpo] art. 142 n.º 3 (vigor 1900-01-01) "inicia as suas operações às 9 horas do 2.º dia seguinte ao da realização do referendo". Start, in hours. -/
def startHour (R : Nat) : Nat := 24 * (R + 2) + 9

/-- Source: LO 4/2000 [corpo] art. 142 n.º 4 (vigor 1900-01-01) "Em caso de adiamento ou declaração de nulidade da votação ... o início das operações tem lugar no 2.º dia seguinte ao da votação". Start day after a postponed / repeated vote on day p. -/
def start142n4 (p : Nat) : Nat := p + 2

/-- Source: LO 4/2000 [corpo] art. 150 n.ºs 1, 3 (vigor 1900-01-01) "reunir-se-á no dia subsequente à realização dessa votação"; "aplicável em caso de declaração de nulidade". Meeting day after a postponed / repeated vote on day p. -/
def meet150 (p : Nat) : Nat := p + 1

/-- Counted from the same vote, arts. 142 n.º 4 and 150 n.º 1 never give the same day. A conflict
only if both govern the same meeting and neither prevails. -/
theorem start142n4_ne_meet150 (p : Nat) : start142n4 p ≠ meet150 p := by
  unfold start142n4 meet150; omega

/-- If art. 142 n.º 4 counted from the original day R, it would just repeat n.º 3. -/
theorem start142n4_readingR_eq_n3 (R : Nat) : 24 * start142n4 R + 9 = startHour R := by
  unfold start142n4 startHour; rfl

/-! ## Arts. 144–146: missing elements, proclamation, acta -/

/-- Source: LO 4/2000 [corpo] art. 144 n.º 2 (vigor 1900-01-01) "designando o presidente nova reunião, dentro das quarenta e oito horas seguintes". Latest hour of the resumed meeting when elements of a polling station are missing at the start. -/
def resumeDeadlineHour (R : Nat) : Nat := startHour R + 48

/-- Source: LO 4/2000 [corpo] art. 145 n.º 1 (vigor 1900-01-01) "A proclamação pelo presidente e a publicação dos resultados fazem-se até ao 4.º dia posterior ao da votação." Last day (restated for the timetable). -/
def proclamationDeadline (R : Nat) : Nat := R + 4

/-- The resumed meeting ends at the latest at 9h of R + 4: 15 hours before the proclamation day ends. -/
theorem resume_fits_proclamation (R : Nat) :
    resumeDeadlineHour R + 15 = 24 * (proclamationDeadline R + 1) := by
  unfold resumeDeadlineHour startHour proclamationDeadline; omega

/-- Source: LO 4/2000 [corpo] art. 146 n.º 2 (vigor 1900-01-01) "Nos dois dias posteriores àquele em que se conclua o apuramento geral, o presidente envia pelo seguro do correio dois exemplares da acta à Comissão Nacional de Eleições." -/
def actaToCneDeadline (conclusion : Nat) : Nat := conclusion + 2

/-- With the count concluded by the proclamation deadline, the acta leaves by R + 6. -/
theorem acta_by_R6 (R c : Nat) (h : c ≤ proclamationDeadline R) : actaToCneDeadline c ≤ R + 6 := by
  unfold actaToCneDeadline proclamationDeadline at *; omega

/-! ## Art. 149: certificates of the acta -/

/-- Source: LO 4/2000 [corpo] art. 149 n.º 1 (vigor 1900-01-01) "Aos partidos ou grupos de cidadãos intervenientes na campanha para o referendo que o requeiram". Who is entitled. -/
def certEntitled (partyOrGroup intervenedInCampaign requested : Bool) : Bool :=
  partyOrGroup && intervenedInCampaign && requested

/-- Source: LO 4/2000 [corpo] art. 149 n.º 2 (vigor 1900-01-01) "emitidas pela secretaria do tribunal responsável pela sua guarda no prazo de três dias". Issue deadline (counted from the request). -/
def certDeadline (requestDay : Nat) : Nat := requestDay + 3

/-! ## Art. 162: travel allowances -/

/-- Source: LO 4/2000 [corpo] art. 162 n.º 1 (vigor 1900-01-01) "indivíduos não vinculados à Administração Pública no exercício de funções para que tenham sido legalmente designados no âmbito da efectivação do referendo". Who is covered. -/
def covered162 (notPublicAdmin legallyDesignated referendumFunction : Bool) : Bool :=
  notPublicAdmin && legallyDesignated && referendumFunction

/-- Source: LO 4/2000 [corpo] art. 162 n.º 2 (vigor 1900-01-01) "com base no estabelecido para a categoria de técnico superior de 1.ª classe, 1.º escalão". Allowance = days × daily rate of that grade (parameter), if covered. -/
def allowance162 (covered : Bool) (days : Nat) (dailyRateRefGrade : Cents) : Cents :=
  if covered then (days : Int) * dailyRateRefGrade else 0

/-! ## Art. 169: accessory penalty -/

/-- Source: LO 4/2000 [corpo] art. 169 (vigor 1900-01-01) "pena acessória de suspensão, de seis meses a cinco anos". Frame in months; applying it at all is discretionary ("pode corresponder ... atenta a concreta gravidade do facto"). -/
def suspensionInFrame (months : Nat) : Bool := decide (6 ≤ months ∧ months ≤ 60)

/-- Source: LO 4/2000 [corpo] art. 169 (vigor 1900-01-01) "dos direitos consignados nos artigos 49.º, 50.º e 51.º, no n.º 3 do artigo 52.º e nos artigos 122.º e 124.º da Constituição". Rights that may be suspended (CRP provisions). -/
def suspendableRights : List String := ["CRP 49", "CRP 50", "CRP 51", "CRP 52.3", "CRP 122", "CRP 124"]

/-- Lawful accessory penalty: none, or a suspension within the frame. -/
def accessoryLawful (imposed : Bool) (months : Nat) : Bool := !imposed || suspensionInFrame months

/-! ## Art. 202: competence for coimas -/

inductive Offender where
  | party | citizensGroup | mediaCompany | advertisingCompany | pollingCompany | venueOwner
  /-- eleito local acting in the exercise of his functions -/
  | localElectedInFunctions
  | other
  deriving DecidableEq, Repr

inductive Organ where
  | cne | presidenteJunta | juizComarca
  deriving DecidableEq, Repr

inductive Appeal where
  | stjCriminal | tribunalCompetente
  deriving DecidableEq, Repr

/-- Source: LO 4/2000 [corpo] art. 202 n.ºs 1–3 (vigor 1900-01-01). CNE for parties, groups and media/advertising/polling/venue companies; juiz da comarca (process by the MP) for eleitos locais in functions; otherwise the presidente da junta de freguesia of the place. -/
def competent202 : Offender → Organ
  | .party | .citizensGroup | .mediaCompany | .advertisingCompany | .pollingCompany | .venueOwner => .cne
  | .localElectedInFunctions => .juizComarca
  | .other => .presidenteJunta

/-- Source: LO 4/2000 [corpo] art. 202 n.ºs 1–3 (vigor 1900-01-01) "com recurso para a secção criminal do Supremo Tribunal de Justiça"; "com recurso para o tribunal competente". Appeal route. -/
def appeal202 (o : Offender) : Appeal :=
  match competent202 o with
  | .presidenteJunta => .tribunalCompetente
  | _ => .stjCriminal

/-! ## Art. 203: proceeds of coimas -/

/-- Source: LO 4/2000 [corpo] art. 203 a) (vigor 1900-01-01) "60% para o Estado". -/
def stateShare (total : Cents) : Cents := total * 60 / 100

/-- Source: LO 4/2000 [corpo] art. 203 b) (vigor 1900-01-01) "40% para a autarquia local em que tenha lugar o referendo". Remainder after the State share. -/
def localShare (total : Cents) : Cents := total - stateShare total

theorem shares_sum (t : Cents) : stateShare t + localShare t = t := by
  unfold localShare Cents at *; omega

theorem local_at_least_40 (t : Cents) : 40 * t ≤ 100 * localShare t := by
  unfold localShare stateShare Cents at *; omega

/-! ## Art. 225: TC register -/

/-- Source: LO 4/2000 [corpo] art. 225 n.º 2 (vigor 1900-01-01) "comunica ao Presidente do Tribunal Constitucional a data de realização do referendo, nos cinco dias subsequentes à data da sua marcação". -/
def dateNoticeDeadline (fixingDay : Nat) : Nat := fixingDay + 5

/-- Source: LO 4/2000 [corpo] art. 147 n.º 2 (vigor 1900-01-01) "A Comissão Nacional de Eleições enviará o mapa, no prazo de oito dias". -/
def mapPeriod147 : Nat := 8

/-- Source: LO 4/2000 [corpo] art. 225 n.º 3 (vigor 1900-01-01) "envia ao Presidente do Tribunal Constitucional o mapa dos resultados do referendo ... no prazo previsto no n.º 2 do mesmo artigo". Same 8 days as art. 147 n.º 2, from the same (unspecified) trigger. -/
def mapToTcDeadline (trigger : Nat) : Nat := trigger + mapPeriod147

end Law.Acts.LO_4_2000.P014
