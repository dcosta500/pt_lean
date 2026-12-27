import Law.Common
import Law.Prazos.Auxiliares

/-!
# Lei 66-B/2012 (Orçamento do Estado para 2013), batch 027: arts. 7, 9, 10, 13, 14, 16, 35, 36, 45, 54, 55, 59, 61,
# 63, 64, 65, 66

## Articles formalized
* art. 7 (transfer of housing stock): eligible recipients and conditions (n.º 1), sale to residents and renda apoiada
  (n.ºs 3, 4), demolition only for municipal recipients with rehousing (n.º 5), the inventory deadline (n.º 6) and the
  decree-law deadline (n.º 7).
* art. 9 (Polis): the 6 000 000 € ceiling and the finance authorisation.
* art. 10 (reorganisation of services in 2013): admissible reorganisations (n.º 1), creation of services (n.º 2), no
  increase in dirigentes (n.º 3).
* art. 13 (retention of transfers): which debts (n.º 1), the 5 % cap for the regions (n.º 2), the local-authority regime
  as a parameter (n.º 3), the n.º 6 retention.
* art. 14 (foundations): the 50 % aggravation and its lowering by despacho (n.ºs 1, 13), the prohibition (n.º 2),
  the binding opinion and its conditions (n.ºs 4, 7), municipal transfers and the 30-day communication (n.º 5), the
  exceptions (n.ºs 6, 10) and the start date for university foundations (n.º 11).
* art. 16 (Lei de Programação Militar): the 40 % + 5,71 % reduction, under two readings.
* art. 35 (ban on pay increases): which acts are barred (n.ºs 1, 2, 4), the n.ºs 6 to 9 exception, the 2013 effect
  date (n.º 7 a)), the n.ºs 18/19 safeguard, service time (n.ºs 12, 13), no retroactivity
  (n.ºs 3 b), 5, 17).
* art. 36 (graduation of contract/volunteer military): three months after the start of complementary instruction.
* art. 45 (overtime): the 12,5 % / 18,75 % / 25 % supplements and their scope (7 h/day and 35 h/week).
* art. 54 (mobility): exceptional extension to 2013-12-31 and the opinion for cedência de interesse público.
* art. 55 (notaries' unpaid leave): one extension of two years, requested in 2013, 2014 or 2015.
* art. 59 (fixed-term contracts): the 50 % reduction or the lower one authorised, no renewals in
  2013, the cumulative conditions of the exception, who authorises, the exclusions, the own
  objectives for teaching and research staff (n.º 12), the transfer cut (n.ºs 7, 8).
* art. 61 (FCT doctorates): 400 hires, 8 900 000 €, quarterly cumulative caps.
* art. 63 (SEE staff): at least 3 % (n.º 1) and 20 % in land transport subject to financial capacity (n.º 2).
* art. 64 (operating costs of public companies): 15 % reduction for loss-making companies
  (n.º 1 a)), a lower weight of operating costs for those with positive EBITDA (n.º 1 b)), 50 %
  saving on travel, communications at most 50 % of the 2009/2010 average.
* art. 65 (local-authority staff): at least 2 %, counting rules (n.ºs 5, 6), information failure treated as
  non-compliance (n.º 4).
* art. 66 (recruitment in local authorities): ban, cumulative conditions of the exception, six-month homologation
  deadline, nullity, quarterly information deadline.

## Modelling choices and readings
* Money is `Cents`, rates `Rate` (milli-percent); percentage targets are checked by cross-multiplication, nothing is
  rounded. Judgment facts ("imprescindível", "relevante interesse público", "capacidade para gerir") are `Bool` inputs.
* The personal scope of arts. 35 and 45 (n.º 9 of art. 27), the scope of art. 62 (cited by art. 63), the entities of
  art. 27 (cited by art. 14 n.º 4), the immovables of art. 5 n.º 1 (art. 13 n.º 6), the measures of art. 29 (art. 64
  n.º 2) and art. 67 (art. 66 n.º 5) are not read here: they are `Bool` inputs. The Lei 2/2007 retention regime for
  local authorities (art. 13 n.º 3) is a parameter.
* "Três meses", "seis meses" are calendar months (`Law.Prazos.addMonths`, day clamped to the end of
  the month).
* Counting: the law gives no rule. The periods for an act or a report (arts. 7 n.ºs 6 and 7, 14
  n.º 5, 66 n.º 7) run in consecutive days or months, and an end on a Sunday or holiday passes to
  the next working day (DL 47344/1966 [anexo] arts. 279 e) and 296; `Law.Prazos.passaFim`). The
  homologation of art. 66 n.º 3 is an act of an administrative procedure: its end passes also from a
  Saturday (CPA of 1991, art. 72 n.º 1 c); the CPA of 2015, art. 87 f), says the same). Regional and
  municipal holidays and tolerância de ponto are not in the calendar.
* Art. 7 n.º 7: "no prazo máximo de três meses após o decurso do prazo referido no número anterior".
  The n.º 6 period ends on Monday, 1 July 2013 (30 June is a Sunday), so the decree-law is due by
  1 October. The other reading counts from 30 June and gives 30 September.
* Art. 35 n.ºs 3 b), 5 and 17: "não podem produzir efeitos em data anterior" is read as before the
  day the article ceases, as n.º 17 says ("àquela cessação"). The other reading of n.ºs 3 b) and 5
  forbids any effect before the change itself.
* Art. 35 n.º 2 d): only internal mobility begun after the entry into force (art. 265: 1 January
  2013, that day included) is barred. A mobility begun before is left outside the ban; the other
  reading catches a new pay difference under n.º 1.
* Art. 59 n.º 3: the reduction to meet is the authorised one, when the exception holds.
  Art. 59 n.º 12: the own objectives replace the 50 % target only; the ban on renewals (n.º 2) still
  reaches teaching and research staff.
* Art. 64 n.º 1 b): the text names no base period for the weight of operating costs; it is an input.
* Art. 66 n.º 3: the "respetiva renovação" is read as a new authorisation, which opens six months
  from its day; it counts only for a homologation not earlier than it. The text does not give the
  length of the renewed period.
* Art. 16: "reduzida ... a) 40 % ... b) 5,71 %" is read additively (45,71 % of the appropriation, default) or
  successively (5,71 % of what is left after 40 %). `lpm_readings_differ` and `lpm_successive_le_additive` show the
  gap. The text does not settle it; recorded as a reading, not a finding.
* Art. 45 n.º 1 b) "horas ou frações subsequentes": every started hour after the first counts as an hour. The input is
  the number of (started) overtime hours. N.º 2 speaks of "o pessoal a que se refere o número anterior", so the
  7 h / 35 h condition also bounds the rest-day supplement.
* Art. 59 n.º 7 / art. 65 n.º 3: the reduction in transfers is "equivalente ao que resultaria, em termos de poupança,
  com a efetiva redução de pessoal prevista". The saving per worker is a parameter; the amount is read as the saving
  of the workers still missing to reach the target (shortfall reading). Under this reading a municipality that did
  reduce by 2 % but failed the information duty of n.º 2 up to the 3rd quarter (n.º 4) is non-compliant but owes a
  zero shortfall (`art65_info_failure_zero_shortfall`); under the other reading (full target saving) it loses the
  whole amount. Both readings are defined; the text does not choose. Recorded here as a note.
* Art. 63 n.º 1 and art. 64 n.º 1 apply "no seu conjunto": the inputs are aggregate totals.
* Art. 64 n.ºs 3 and 4 say "as empresas públicas" without the hospital exception of n.º 1; hospitals E.P.E. are
  read as covered by n.ºs 3 and 4 (literal reading).
* Art. 14 n.º 6 exempts "do disposto nos números anteriores" (n.ºs 1 to 5); n.º 10 excludes the whole article.
* Art. 55: "no ano de 2013 e nos dois anos subsequentes" = requests made in 2013, 2014 or 2015.

## Findings
None.

## Left out
Art. 11 (budget-change authorisations, organisational) is triaged. Art. 7 n.º 2 (form of the transfer), art. 10 n.ºs
4, 5, art. 13 n.ºs 4, 5, art. 14 n.ºs 3, 8, 9, 12, art. 35 n.ºs 10, 11, 14 to 16, 20 to 23, art. 59
n.ºs 4, 6, 13, art. 66 n.ºs 6, 8, 9 are procedural, definitional or liability clauses with no
decidable condition beyond what is encoded. The EBITDA "nulo" that art. 64 n.º 1 a) sets as the aim
of loss-making companies is not encoded: only the 15 % cut that leads to it.
-/

namespace Law.Acts.Lei_66_B_2012.P027

open Law
open Law.Prazos (addMonths calendario passaFim roll)

/-- Euros to cents. -/
def eur (n : Nat) : Int := (n : Int) * 100

/-- `final` is at most `initial` reduced by `r` milli-percent: `final ≤ initial × (1 − r)`. -/
def reducedBy (initial final : Int) (r : Rate) : Bool := decide (final * 100000 ≤ initial * (100000 - r))

/-! ## Art. 7 -/

/-- Possible recipients of the housing stock. -/
inductive Recipient where
  | municipio | empresaMunicipal | ipss | utilidadePublicaAdministrativa | other
  deriving DecidableEq, Repr

/-- Source: Lei 66-B/2012 [corpo] art. 7 n.º 1 (vigor 1900-01-01). IGFSS / IHRU (ex-IGAPHE stock) and CPL may transfer,
free of charge, housing estates to municipalities, municipal companies, IPSS or public-utility bodies that pursue
welfare aims and show capacity to manage the estates. -/
def transferAllowed (transferorIsIgfssIhruOrCpl : Bool) (r : Recipient) (finsAssistenciais capacidadeGestao : Bool) :
    Bool :=
  transferorIsIgfssIhruOrCpl && r != .other && finsAssistenciais && capacidadeGestao

/-- Source: Lei 66-B/2012 [corpo] art. 7 n.º 3 (vigor 1900-01-01). After the transfer, the recipient may sell dwellings
to their residents if the transfer agreement allows it. -/
def saleToResidentsAllowed (transferred agreementAllows : Bool) : Bool := transferred && agreementAllows

/-- Source: Lei 66-B/2012 [corpo] art. 7 n.º 4 (vigor 1900-01-01). Lettings of transferred dwellings are under the
renda apoiada regime (DL 166/93). -/
def rendaApoiadaApplies (transferred : Bool) : Bool := transferred

/-- Source: Lei 66-B/2012 [corpo] art. 7 n.º 5 (vigor 1900-01-01). Demolition is possible only for stock transferred to
municipalities or municipal companies, in urban renewal/rehabilitation operations, under the cession deed, and if the
municipality assures rehousing. -/
def demolitionAllowed (r : Recipient) (renovacaoOuReabilitacao autoPermite realojamentoAssegurado : Bool) : Bool :=
  (r == .municipio || r == .empresaMunicipal) && renovacaoOuReabilitacao && autoPermite && realojamentoAssegurado

/-- The end of the 1st half of 2013, passed from a Sunday.

Source: Lei 66-B/2012 [corpo] art. 7 n.º 6 (vigor 1900-01-01). -/
def inventoryDeadline : Date := passaFim ⟨2013, 6, 30⟩

/-- Source: Lei 66-B/2012 [corpo] art. 7 n.º 6 (vigor 1900-01-01). The district assemblies must deliver the inventory
of their real estate by the end of the 1st half of 2013. -/
def inventoryOnTime (entrega : Date) : Bool := decide (entrega ≤ inventoryDeadline)

/-- The last day for the decree-law on the inventoried stock: three months after the n.º 6 period
has run.

Source: Lei 66-B/2012 [corpo] art. 7 n.º 7 (vigor 1900-01-01). -/
def destinoDecreeDeadline : Date := passaFim (addMonths inventoryDeadline 3)

theorem destinoDecreeDeadline_eq : destinoDecreeDeadline = ⟨2013, 10, 1⟩ := by decide +kernel

/-- 30 June 2013 is a Sunday: an inventory of 1 July is in time. -/
example : inventoryOnTime ⟨2013, 7, 1⟩ = true ∧ inventoryOnTime ⟨2013, 7, 2⟩ = false := by
  decide +kernel

theorem ipss_cannot_demolish (a b c : Bool) : demolitionAllowed .ipss a b c = false := by
  simp [demolitionAllowed]

/-! ## Art. 9 -/

/-- Source: Lei 66-B/2012 [corpo] art. 9 (vigor 1900-01-01). Polis Litoral share capital may be allocated to Polis
cidades debts, with the finance minister's authorisation, up to 6 000 000 €. -/
def polisAllocationAllowed (autorizacaoFinancas : Bool) (montante : Cents) : Bool :=
  autorizacaoFinancas && decide (0 ≤ montante) && decide (montante ≤ eur 6000000)

/-! ## Art. 10 -/

/-- Source: Lei 66-B/2012 [corpo] art. 10 n.º 1 (vigor 1900-01-01). In 2013 only reorganisations within the
cross-cutting reduction of dirigentes/structures, or that reduce expenditure, or that improve the operational
effectiveness of the security forces, are admitted. -/
def reorganizationAdmissible (ano : Nat) (reducaoTransversal diminuiDespesa eficaciaForcasSeguranca : Bool) : Bool :=
  ano != 2013 || reducaoTransversal || diminuiDespesa || eficaciaForcasSeguranca

/-- Source: Lei 66-B/2012 [corpo] art. 10 n.º 2 (vigor 1900-01-01). A new service or structure needs the extinction or
rationalisation of existing ones in the same ministry with a decrease in expenditure. -/
def creationAllowed (compensadaMesmoMinisterio diminuiDespesa : Bool) : Bool :=
  compensadaMesmoMinisterio && diminuiDespesa

/-- Source: Lei 66-B/2012 [corpo] art. 10 n.º 3 (vigor 1900-01-01). The number of dirigentes (posts actually filled)
may not increase, unless expenditure decreases. -/
def dirigentesRuleMet (providosAntes providosDepois : Nat) (diminuiDespesa : Bool) : Bool :=
  decide (providosDepois ≤ providosAntes) || diminuiDespesa

/-! ## Art. 13 -/

/-- Kind of entity whose transfers are retained. -/
inductive Transferee where
  | organismoAutonomo | regiaoAutonoma | autarquia
  deriving DecidableEq, Repr

/-- Source: Lei 66-B/2012 [corpo] art. 13 n.º 1 (vigor 1900-01-01). Only due and enforceable debts to CGA, ADSE, SNS,
social security, DGTF, taxes/contributions or from misuse of EU funds can ground a retention. -/
def retainableDebt (vencidoExigivel credorElegivel : Bool) : Bool := vencidoExigivel && credorElegivel

/-- Source: Lei 66-B/2012 [corpo] art. 13 n.º 2 (vigor 1900-01-01). Maximum retention: the eligible debt, capped at 5 % of
the annual transfer for the regions; for local authorities the Lei 2/2007 cap (n.º 3) is a parameter. Result in
units of 10⁻⁵ cent. -/
def maxRetention (t : Transferee) (debitoElegivel transferenciaAnual : Cents) (capLei2_2007 : Int) : Int :=
  let d := debitoElegivel * 100000
  match t with
  | .organismoAutonomo => d
  | .regiaoAutonoma => min d (scaled transferenciaAnual 5000)
  | .autarquia => min d capLei2_2007

/-- Source: Lei 66-B/2012 [corpo] art. 13 n.º 6 (vigor 1900-01-01). Local-authority transfers may also be retained for
due and enforceable debts to the State from the sale, encumbrance or letting of the art. 5 n.º 1 immovables. -/
def retentionArt5Allowed (t : Transferee) (vencidoExigivel debitoImoveisArt5 : Bool) : Bool :=
  t == .autarquia && vencidoExigivel && debitoImoveisArt5

theorem region_retention_le_five_percent (d tr c : Int) :
    maxRetention .regiaoAutonoma d tr c ≤ scaled tr 5000 := by
  simp [maxRetention]; omega

/-! ## Art. 14 -/

/-- In 2013 the reduction of transfers to the foundations of RCM 79-A/2012 is the initial reduction
aggravated by 50 %; a despacho (n.º 13) may set a lower aggravation. Result in units of 10⁻⁵ cent.
It is not capped at the transfer: an initial reduction above two thirds of it gives more than the
transfer, and the caller caps it.

Source: Lei 66-B/2012 [corpo] art. 14 n.º 1, n.º 13 (vigor 1900-01-01). -/
def foundationReduction (reducaoInicial : Cents) (agravamentoDespacho : Option Rate) : Int :=
  let a := match agravamentoDespacho with
    | some r => max 0 (min r 50000)
    | none => 50000
  reducaoInicial * 100000 + scaled reducaoInicial a

/-- Facts about a transfer to a foundation. -/
structure FoundationTransfer where
  destinatarioN10 : Bool          -- ISCTE, U. Porto, U. Aveiro or FCCN (n.º 10)
  excecaoN6 : Bool                -- MSSS protocol/programmes, or competitive science funding (n.º 6)
  fundacaoUniversitaria : Bool    -- n.º 11
  data : Date
  acedeuCenso : Bool              -- n.º 2
  informacaoImpediuAvaliacao : Bool  -- n.º 2: incomplete or wrong information
  porMunicipio : Bool             -- n.º 5
  entidadeArt27 : Bool            -- n.º 4
  parecerFavoravel : Bool

/-- Source: Lei 66-B/2012 [corpo] art. 14 n.º 11 (vigor 1900-01-01). The article reaches university foundations only
from the start of the 2nd half of 2013; n.º 10 excludes the listed recipients altogether. -/
def art14Applies (t : FoundationTransfer) : Bool :=
  !t.destinatarioN10 && (!t.fundacaoUniversitaria || decide (⟨2013, 7, 1⟩ ≤ t.data))

/-- Transfer lawful under n.ºs 2, 4, 5, 6 and 10: foundations outside the census, or whose
incomplete or wrong information made their evaluation impossible, get nothing; transfers by
art. 27 entities need a favourable binding opinion; municipal transfers need none; n.º 6
transfers are exempt from n.ºs 1 to 5.

Source: Lei 66-B/2012 [corpo] art. 14 n.º 2, n.º 4, n.º 5, n.º 6, n.º 10 (vigor 1900-01-01). -/
def foundationTransferAllowed (t : FoundationTransfer) : Bool :=
  !art14Applies t || t.excecaoN6 ||
    (t.acedeuCenso && !t.informacaoImpediuAvaliacao &&
      (t.porMunicipio || !t.entidadeArt27 || t.parecerFavoravel))

/-- Source: Lei 66-B/2012 [corpo] art. 14 n.º 7 (vigor 1900-01-01). A favourable opinion requires compliance with RCM
79-A/2012, with Lei 1/2012 by the transferring body, and validation under the Lei-Quadro das Fundações. -/
def parecerMayBeFavourable (cumpreRcm cumpreLei1_2012 validaLeiQuadro : Bool) : Bool :=
  cumpreRcm && cumpreLei1_2012 && validaLeiQuadro

/-- The last of the 30 days to report a municipal transfer to a foundation to the IGF, passed from a
Sunday or holiday.

Source: Lei 66-B/2012 [corpo] art. 14 n.º 5 (vigor 1900-01-01). -/
def municipalCommunicationDeadline (transferencia : Date) : Date :=
  passaFim (transferencia.addDays 30)

/-- A transfer of 15 February 2013: the 30th day is Sunday, 17 March. -/
example : municipalCommunicationDeadline ⟨2013, 2, 15⟩ = ⟨2013, 3, 18⟩ := by decide +kernel

theorem foundationReduction_despacho_le_default (x : Int) (h : 0 ≤ x) (r : Int) :
    foundationReduction x (some r) ≤ foundationReduction x none := by
  simp only [foundationReduction, scaled]
  have h1 : max 0 (min r 50000) ≤ 50000 := Int.max_le.mpr ⟨by decide, Int.min_le_right _ _⟩
  have := Int.mul_le_mul_of_nonneg_left h1 h
  omega

/-- Without the census a foundation gets nothing, unless the transfer is under n.º 6 or outside the article. -/
theorem no_census_blocks (t : FoundationTransfer) (h : t.acedeuCenso = false) (hn6 : t.excecaoN6 = false)
    (ha : art14Applies t = true) : foundationTransferAllowed t = false := by
  simp [foundationTransferAllowed, h, hn6, ha]

/-! ## Art. 16 -/

/-- Source: Lei 66-B/2012 [corpo] art. 16 (vigor 1900-01-01). 2013 reduction of the LPM appropriation, additive reading:
40 % + 5,71 % = 45,71 % of the appropriation (units of 10⁻⁵ cent). -/
def lpmReductionAdditive (dotacao : Cents) : Int := scaled dotacao 40000 + scaled dotacao 5710

/-- Source: Lei 66-B/2012 [corpo] art. 16 (vigor 1900-01-01). Successive reading: 5,71 % applies to what is left after
the 40 % cut (units of 10⁻¹⁰ cent). -/
def lpmReductionSuccessive (dotacao : Cents) : Int :=
  scaled dotacao 40000 * 100000 + scaled (dotacao * 100000 - scaled dotacao 40000) 5710

/-- The two readings, put on the same scale, differ for every positive appropriation. -/
theorem lpm_readings_differ (d : Int) (h : 0 < d) :
    lpmReductionSuccessive d < lpmReductionAdditive d * 100000 := by
  simp only [lpmReductionSuccessive, lpmReductionAdditive, scaled]
  rw [Int.sub_mul, Int.add_mul]
  omega

theorem lpm_successive_le_additive (d : Int) (h : 0 ≤ d) :
    lpmReductionSuccessive d ≤ lpmReductionAdditive d * 100000 := by
  simp only [lpmReductionSuccessive, lpmReductionAdditive, scaled]
  rw [Int.sub_mul, Int.add_mul]
  omega

/-! ## Art. 35 -/

/-- Acts that may amount to a pay increase. -/
inductive PayAct where
  | posicionamento | progressao | promocao | nomeacaoSuperior | graduacao | premio | concursoSuperior
  | mobilidadeRemuneracaoDiferente (inicio : Date)   -- n.º 2 d): the day the mobility began
  | mudancaCategoriaParaCargo   -- n.º 6: change needed to hold a post, or graduation for international posts
  | reposicionamentoTransicao   -- n.ºs 18, 19
  deriving DecidableEq, Repr

/-- Requirements of the n.ºs 6 to 9 exception. -/
structure CargoException where
  cargoPrevistoLei : Bool          -- a)
  mudancaCondicaoDoCargo : Bool    -- b)
  requisitosGerais : Bool          -- c)
  imprescindivel : Bool            -- d)
  despachoFavoravel : Bool         -- n.º 8 (and n.º 9: before the competition)

/-- Source: Lei 66-B/2012 [corpo] art. 35 n.º 6 (vigor 1900-01-01). Category/rank changes needed for a post, and
graduations for international posts, escape the ban if a) to d) hold cumulatively and the n.º 8 despacho is favourable. -/
def cargoExceptionMet (e : CargoException) : Bool :=
  e.cargoPrevistoLei && e.mudancaCondicaoDoCargo && e.requisitosGerais && e.imprescindivel && e.despachoFavoravel

/-- Source: Lei 66-B/2012 [corpo] art. 35 n.º 7 (vigor 1900-01-01). In 2013 the exception also covers rank changes of
the armed forces, GNR, PSP, SEF, PJ, Polícia Marítima, militarised staff and prison guards, if justified, with no rise
in staff costs, and with the n.º 8 despacho. -/
def securityForcesExceptionMet (ano : Nat) (forcaN7 justificada semAumentoDespesa despachoFavoravel : Bool) : Bool :=
  ano == 2013 && forcaN7 && justificada && semAumentoDespesa && despachoFavoravel

/-- The entry into force of the law, after which a mobility is a new one for n.º 2 d).

Source: Lei 66-B/2012 [corpo] art. 265 (vigor 1900-01-01). -/
def entradaEmVigor : Date := ⟨2013, 1, 1⟩

/-- Lawfulness of an act for staff within n.º 9 of art. 27: every pay increase (n.ºs 1, 2) is
barred, a different pay in internal mobility only if the mobility began after the entry into force;
promotions are allowed only if they had to occur before 2010-12-31 under the general law (n.º 4);
the n.ºs 6/7 exceptions, also where the change depends on a competition of its own (n.º 9, whose
despacho comes before the competition opens), and the n.ºs 18/19 transitions are safeguarded.

Source: Lei 66-B/2012 [corpo] art. 35 n.º 2, n.º 4, n.º 6, n.º 9 (vigor 1900-01-01). -/
def payActAllowed (abrangido : Bool) (a : PayAct) (promocaoDevidaAntes2011 : Bool) (e : CargoException)
    (excecaoN7 : Bool) : Bool :=
  if !abrangido then true else
  match a with
  | .reposicionamentoTransicao => true
  | .promocao => promocaoDevidaAntes2011 || cargoExceptionMet e || excecaoN7
  | .mobilidadeRemuneracaoDiferente inicio => decide (inicio < entradaEmVigor)
  | .mudancaCategoriaParaCargo | .graduacao | .concursoSuperior => cargoExceptionMet e || excecaoN7
  | _ => false

/-- Source: Lei 66-B/2012 [corpo] art. 35 n.º 7 (vigor 1900-01-01). a): pay effects of an n.º 7 change start on the day
after publication of the instrument in the Diário da República. -/
def n7PayEffectDate (publicacao : Date) : Date := publicacao.addDays 1

/-- Source: Lei 66-B/2012 [corpo] art. 35 n.º 12 (vigor 1900-01-01). Service time while the article is in force does not
count for promotion/progression; n.º 13: it does count for the n.º 7 staff for rank changes. -/
def serviceTimeCounts (abrangido pessoalN7 paraMudancaCategoria : Bool) : Bool :=
  !abrangido || (pessoalN7 && paraMudancaCategoria)

/-- A change made after the article ceases may not take effect before it ceased. `cessacao` is the
first day on which the article is no longer in force; a change made before it is not reached here.

Source: Lei 66-B/2012 [corpo] art. 35 n.º 3 b), n.º 5, n.º 17 (vigor 1900-01-01). -/
def effectDateLawful (cessacao dataAlteracao dataEfeitos : Date) : Bool :=
  decide (dataAlteracao < cessacao) || decide (cessacao ≤ dataEfeitos)

/-- With the article ceased on 1 January 2014, a change of 1 March 2014 may take effect from that
day, and not from 31 December 2013. -/
example : effectDateLawful ⟨2014, 1, 1⟩ ⟨2014, 3, 1⟩ ⟨2014, 1, 1⟩ = true ∧
    effectDateLawful ⟨2014, 1, 1⟩ ⟨2014, 3, 1⟩ ⟨2013, 12, 31⟩ = false := by
  decide

/-- An authorised change of category through its own competition is lawful. A different pay in a
mobility begun in 2012 is lawful, and not in one begun on 1 January 2013. -/
example : payActAllowed true .concursoSuperior false ⟨true, true, true, true, true⟩ false = true ∧
    [⟨2012, 12, 31⟩, ⟨2013, 1, 1⟩].map (fun d => payActAllowed true
      (.mobilidadeRemuneracaoDiferente d) false ⟨false, false, false, false, false⟩ false) =
      [true, false] := by
  decide

theorem prize_always_barred (p : Bool) (e : CargoException) (n7 : Bool) :
    payActAllowed true .premio p e n7 = false := by
  simp [payActAllowed]

theorem promotion_without_exceptions_barred (e : CargoException) (h : cargoExceptionMet e = false) :
    payActAllowed true .promocao false e false = false := by
  simp [payActAllowed, h]

/-! ## Art. 36 -/

/-- Source: Lei 66-B/2012 [corpo] art. 36 n.º 1 (vigor 1900-01-01). The graduations of EMFAR arts. 294 n.º 2, 305 n.º 3
and 311 n.º 2 occur three months after the start of complementary instruction. -/
def graduationDate (inicioInstrucao : Date) : Date := addMonths inicioInstrucao 3

/-- Source: Lei 66-B/2012 [corpo] art. 36 n.º 2 (vigor 1900-01-01). If complementary instruction ends before three
months, promotion at its end is not prejudiced. -/
def promotionAtEndOfInstruction (inicio fim : Date) : Bool := decide (fim < graduationDate inicio)

theorem graduation_example : graduationDate ⟨2013, 11, 30⟩ = ⟨2014, 2, 28⟩ := by decide

/-! ## Art. 45 -/

/-- Source: Lei 66-B/2012 [corpo] art. 45 n.º 1 (vigor 1900-01-01). During the PAEF, for staff of art. 27 n.º 9 whose
normal working time is at most 7 h/day and 35 h/week, overtime on a normal working day is paid with 12,5 % of the
hourly pay for the first hour and 18,75 % for each later (started) hour; `none` when the article does not apply. Units:
10⁻⁵ cent. -/
def overtimeNormalDay (paef abrangido : Bool) (horasDia horasSemana : Nat) (retribuicaoHoraria : Cents)
    (horas : Nat) : Option Int :=
  if paef && abrangido && horasDia ≤ 7 && horasSemana ≤ 35 then
    some (if horas = 0 then 0 else scaled retribuicaoHoraria 12500 + scaled retribuicaoHoraria 18750 * (horas - 1 : Nat))
  else none

/-- Source: Lei 66-B/2012 [corpo] art. 45 n.º 2 (vigor 1900-01-01). Overtime on a weekly rest day (mandatory or
complementary) or a holiday: 25 % of the hourly pay per hour, same personal scope. Units: 10⁻⁵ cent. -/
def overtimeRestDay (paef abrangido : Bool) (horasDia horasSemana : Nat) (retribuicaoHoraria : Cents)
    (horas : Nat) : Option Int :=
  if paef && abrangido && horasDia ≤ 7 && horasSemana ≤ 35 then
    some (scaled retribuicaoHoraria 25000 * horas)
  else none

/-- A rest-day hour always pays more than any hour on a normal day (for positive pay). -/
theorem rest_day_above_normal_day (r : Int) (hr : 0 < r) (h : Nat) (hh : 0 < h) :
    ∀ a b, overtimeNormalDay true true 7 35 r h = some a → overtimeRestDay true true 7 35 r h = some b → a < b := by
  intro a b ha hb
  simp [overtimeNormalDay] at ha
  simp [overtimeRestDay] at hb
  subst ha hb
  have h0 : h ≠ 0 := by omega
  simp only [h0, if_false, scaled]
  obtain ⟨k, rfl⟩ : ∃ k, h = k + 1 := ⟨h - 1, by omega⟩
  simp only [Nat.add_sub_cancel]
  push_cast
  rw [Int.mul_add, Int.mul_one]
  have : r * 18750 * (k : Int) ≤ r * 25000 * (k : Int) :=
    Int.mul_le_mul_of_nonneg_right (by omega) (by omega)
  omega

/-- Staff with an 8-hour normal day are outside the art. 45 regime (cliff at 7 h). -/
theorem overtime_scope_cliff (r : Cents) (h : Nat) :
    (overtimeNormalDay true true 7 35 r h).isSome = true ∧ overtimeNormalDay true true 8 35 r h = none := by
  simp [overtimeNormalDay]

/-! ## Art. 54 -/

/-- Source: Lei 66-B/2012 [corpo] art. 54 n.º 1 a 4 (vigor 1900-01-01). By agreement, a mobility may
be extended up to 2013-12-31 if it exists at the law's entry into force and its maximum duration
ends in 2013 (n.º 1), or if it ended on 2012-12-31 (n.º 2). A cedência de interesse público also
needs the favourable opinion of n.º 3 (n.º 4: of the executive body in local authorities). -/
def mobilityExtensionAllowed (existiaAEntradaEmVigor : Bool) (termo : Date)
    (acordo cedencia parecerFavoravel : Bool) (novoTermo : Date) : Bool :=
  ((existiaAEntradaEmVigor && termo.y == 2013) || termo == ⟨2012, 12, 31⟩) && acordo &&
    (!cedencia || parecerFavoravel) && decide (novoTermo ≤ ⟨2013, 12, 31⟩)

/-- A mobility that ended on 2012-12-31 no longer exists on 2013-01-01 and may still be extended.
One whose limit is in 2013 has to exist on that day. -/
example : mobilityExtensionAllowed false ⟨2012, 12, 31⟩ true false false ⟨2013, 12, 31⟩ = true ∧
    mobilityExtensionAllowed false ⟨2013, 6, 30⟩ true false false ⟨2013, 12, 31⟩ = false := by
  decide

/-! ## Art. 55 -/

/-- Source: Lei 66-B/2012 [corpo] art. 55 (vigor 1900-01-01). Notaries and notarial officers may obtain, on request
made in 2013, 2014 or 2015, one single extension of two years of the maximum length of their leave; returns the new
maximum (in years) or `none`. -/
def notaryLeaveMax (anoRequerimento : Nat) (jaProrrogada : Bool) (duracaoMaxima : Nat) : Option Nat :=
  if 2013 ≤ anoRequerimento && anoRequerimento ≤ 2015 && !jaProrrogada then some (duracaoMaxima + 2) else none

theorem notary_single_extension (a d : Nat) : notaryLeaveMax a true d = none := by
  simp [notaryLeaveMax]

/-! ## Art. 59 -/

/-- Conditions of the art. 59 n.º 3 exception. -/
structure FixedTermException where
  interessePublico : Bool        -- a)
  semMobilidade : Bool           -- b)
  encargosOrcamentados : Bool    -- c)
  reducao2PorCento : Bool        -- d)
  parecerTutela : Bool           -- e)
  deveresInformacao : Bool       -- f)
  autorizacao : Bool             -- finance + AP ministers, or the regional/local own organs (n.º 9)

/-- Source: Lei 66-B/2012 [corpo] art. 59 n.º 3 (vigor 1900-01-01). The exception (lower reduction, renewals) needs the
authorisation and all of a) to f). -/
def fixedTermExceptionMet (e : FixedTermException) : Bool :=
  e.interessePublico && e.semMobilidade && e.encargosOrcamentados && e.reducao2PorCento && e.parecerTutela &&
    e.deveresInformacao && e.autorizacao

/-- Source: Lei 66-B/2012 [corpo] art. 59 n.º 10 (vigor 1900-01-01). Excluded: armed forces in volunteer/contract regime
(n.º 10) and GNR/PSP trainees (n.º 11). -/
def art59Applies (militarRVRC formandoGnrPsp : Bool) : Bool := !militarRVRC && !formandoGnrPsp

/-- Teaching and research staff hired under their own term rules have specific reduction objectives
instead of the 50 % target.

Source: Lei 66-B/2012 [corpo] art. 59 n.º 1, n.º 12 (vigor 1900-01-01). -/
def fixedTermTargetApplies (militarRVRC formandoGnrPsp regrasProprias : Bool) : Bool :=
  art59Applies militarRVRC formandoGnrPsp && !regrasProprias

/-- The reduction to meet, in milli-percent: 50 %, or the lower one authorised (`autorizada`) when
the n.º 3 exception holds.

Source: Lei 66-B/2012 [corpo] art. 59 n.º 1, n.º 3 (vigor 1900-01-01). -/
def fixedTermRequiredRate (e : FixedTermException) (autorizada : Rate) : Rate :=
  if fixedTermExceptionMet e then min autorizada 50000 else 50000

/-- By 2013-12-31 the number of fixed-term workers and transitional appointees (not co-financed by
EU funds) is cut by at least the required rate against 2012-12-31.

Source: Lei 66-B/2012 [corpo] art. 59 n.º 1, n.º 3 (vigor 1900-01-01). -/
def fixedTermReductionMet (em2012 final : Nat) (e : FixedTermException)
    (autorizada : Rate) : Bool :=
  reducedBy em2012 final (fixedTermRequiredRate e autorizada)

/-- With a reduction of 30 % authorised, keeping all 10 workers breaches it and keeping 7 meets
it. -/
example : [10, 7].map (fun final =>
    fixedTermReductionMet 10 final ⟨true, true, true, true, true, true, true⟩ 30000) =
      [false, true] := by
  decide

/-- Source: Lei 66-B/2012 [corpo] art. 59 n.º 2 (vigor 1900-01-01). No renewals in 2013 without the n.º 3 exception;
n.º 5: renewals in breach are null. -/
def renewalValid (ano : Nat) (e : FixedTermException) : Bool := ano != 2013 || fixedTermExceptionMet e

/-- Local authorities (and regions, n.º 8) in breach lose transfers equal to the saving of the
missing reduction plus the amount spent on unlawful renewals (shortfall reading;
`poupancaPorTrabalhador` is a parameter). The missing reduction is measured against the required
rate.

Source: Lei 66-B/2012 [corpo] art. 59 n.º 3, n.º 7, n.º 8 (vigor 1900-01-01). -/
def fixedTermTransferCut (em2012 final : Nat) (e : FixedTermException) (autorizada : Rate)
    (poupancaPorTrabalhador gastoRenovacoes : Cents) : Int :=
  -- the largest headcount that meets the required cut
  let teto : Nat := em2012 * (100000 - fixedTermRequiredRate e autorizada).toNat / 100000
  poupancaPorTrabalhador * ((final - teto : Nat) : Int) + gastoRenovacoes

/-- A body that met the authorised 30 % loses nothing; without the exception two workers are
missing. -/
example : fixedTermTransferCut 10 7 ⟨true, true, true, true, true, true, true⟩ 30000 100 0 = 0 ∧
    fixedTermTransferCut 10 7 ⟨true, true, true, true, true, true, false⟩ 30000 100 0 = 200 := by
  decide

theorem renewal_2013_needs_exception (e : FixedTermException) (h : fixedTermExceptionMet e = false) :
    renewalValid 2013 e = false := by
  simp [renewalValid, h]

/-! ## Art. 61 -/

/-- Source: Lei 66-B/2012 [corpo] art. 61 n.º 3 (vigor 1900-01-01). Cumulative cap on FCT doctoral hires by the end of
quarter `q` (1 to 4) of 2013: 100, 200, 300, 400. -/
def fctCumulativeCap (q : Nat) : Nat := 100 * min q 4

/-- Source: Lei 66-B/2012 [corpo] art. 61 n.º 1 (vigor 1900-01-01). In 2013 FCT may fund at most 400 new doctoral hires
for a total public expenditure of 8 900 000 €; `cumulativas q` is the number hired up to the end of quarter q. -/
def fctPlanLawful (cumulativas : Nat → Nat) (despesa : Cents) : Bool :=
  (List.range 4).all (fun i => decide (cumulativas (i + 1) ≤ fctCumulativeCap (i + 1))) &&
    decide (despesa ≤ eur 8900000)

/-- Funding all 400 hires within the ceiling leaves at most 22 250 € per hire on average. -/
theorem fct_average_per_hire (despesa : Int) (h : despesa ≤ eur 8900000) : despesa ≤ 400 * eur 22250 := by
  simp [eur] at *; omega

/-! ## Art. 63 -/

/-- Source: Lei 66-B/2012 [corpo] art. 63 n.º 1 (vigor 1900-01-01). In 2013 the SEE public companies and EPE (except
hospitals E.P.E.), taken together, cut their staff by at least 3 % against 2012-12-31. -/
def seeReductionMet (em2012 final : Nat) : Bool := reducedBy em2012 final 3000

/-- Source: Lei 66-B/2012 [corpo] art. 63 n.º 2 (vigor 1900-01-01). Land transport and rail infrastructure companies
(and their participated companies) cut 20 % against 2011-01-01, subject to their financial capacity to pay severance. -/
def transportReductionMet (em2011 final : Nat) (disponibilidadeFinanceira : Bool) : Bool :=
  !disponibilidadeFinanceira || reducedBy em2011 final 20000

/-! ## Art. 64 -/

/-- Source: Lei 66-B/2012 [corpo] art. 64 n.º 1 (vigor 1900-01-01). a): during the PAEF a loss-making public company
(not a hospital E.P.E.) cuts COGS + external supplies + staff costs (staff costs net of severance and art. 29 measures,
n.º 2) by 15 % in 2013 against 2010. -/
def deficitCompanyCostsMet (custos2010 custos2013 : Cents) : Bool := reducedBy custos2010 custos2013 15000

/-- A public company with positive EBITDA lowers the weight of operating costs in turnover; the
figures of the base period and of the year are aggregate totals.

Source: Lei 66-B/2012 [corpo] art. 64 n.º 1 b) (vigor 1900-01-01). -/
def profitableCompanyWeightMet (gastosBase volumeBase gastos volume : Cents) : Bool :=
  decide (0 < volumeBase) && decide (0 < volume) &&
    decide (gastos * volumeBase < gastosBase * volume)

/-- Costs that grow less than turnover lower their weight; an unchanged weight does not. -/
example : profitableCompanyWeightMet 80 100 90 120 = true ∧
    profitableCompanyWeightMet 80 100 96 120 = false := by
  decide

/-- Source: Lei 66-B/2012 [corpo] art. 64 n.º 3 (vigor 1900-01-01). Travel, allowances and lodging in 2013: a saving of
at least 50 % against 2010. -/
def travelSavingMet (gasto2010 gasto2013 : Cents) : Bool := reducedBy gasto2010 gasto2013 50000

/-- Source: Lei 66-B/2012 [corpo] art. 64 n.º 4 (vigor 1900-01-01). Communications at most 50 % of the 2009/2010
average. -/
def communicationsMet (g2009 g2010 g : Cents) : Bool := decide (4 * g ≤ g2009 + g2010)

/-! ## Art. 65 -/

/-- Workers counted for the art. 65 target. -/
structure LocalHeadcount where
  municipio : Nat
  educacaoTransferida : Nat       -- n.º 5: not counted (subset of `municipio`)
  empresasLocaisDominadas : Nat   -- n.º 6: counted
  /-- municipal workers in AM/CIM under mobility (n.º 6): counted, assumed not in `municipio` -/
  mobilidadeAmCim : Nat

/-- Source: Lei 66-B/2012 [corpo] art. 65 n.º 5 (vigor 1900-01-01). Headcount for n.º 1: education staff from transferred
competences excluded (n.º 5); local companies under dominant influence and municipal staff in AM/CIM included (n.º 6). -/
def localCount (h : LocalHeadcount) : Nat :=
  h.municipio - h.educacaoTransferida + h.empresasLocaisDominadas + h.mobilidadeAmCim

/-- Source: Lei 66-B/2012 [corpo] art. 65 n.º 1 (vigor 1900-01-01). In 2013 local authorities cut staff by at least 2 %
against 2012-12-31; n.º 4: failing the quarterly information duty up to the end of Q3 counts as non-compliance. -/
def localReductionCompliant (em2012 final : LocalHeadcount) (informouAte3T : Bool) : Bool :=
  informouAte3T && reducedBy (localCount em2012) (localCount final) 2000

/-- Source: Lei 66-B/2012 [corpo] art. 65 n.º 3 (vigor 1900-01-01). Transfer cut, shortfall reading: saving of the
workers above the largest headcount meeting the 2 % target (`poupanca` per worker is a parameter). -/
def localTransferCutShortfall (em2012 final : Nat) (compliant : Bool) (poupanca : Cents) : Int :=
  if compliant then 0 else poupanca * ((final - em2012 * 98 / 100 : Nat) : Int)

/-- Source: Lei 66-B/2012 [corpo] art. 65 n.º 3 (vigor 1900-01-01). Transfer cut, full-target reading: the saving of the
whole 2 % reduction (units of 10⁻⁵ cent). -/
def localTransferCutFull (em2012 : Nat) (compliant : Bool) (poupanca : Cents) : Int :=
  if compliant then 0 else scaled poupanca ((em2012 : Int) * 2000)

theorem art65_info_failure_noncompliant (a b : LocalHeadcount) :
    localReductionCompliant a b false = false := by simp [localReductionCompliant]

/-- Under the shortfall reading, an authority that met the 2 % cut but failed to report owes nothing. -/
theorem art65_info_failure_zero_shortfall (e f : Nat) (p : Cents) (h : f * 100 ≤ e * 98) :
    localTransferCutShortfall e f false p = 0 := by
  simp only [localTransferCutShortfall]
  have : f - e * 98 / 100 = 0 := by omega
  simp [this]

/-- The full-target reading, by contrast, takes the whole saving from the same authority. -/
theorem art65_readings_differ :
    localTransferCutShortfall 100 98 false 100000 = 0 ∧ localTransferCutFull 100 false 100000 = 20000000000 := by
  decide

/-! ## Art. 66 -/

/-- Conditions of the art. 66 n.º 2 exception. -/
structure LocalRecruitment where
  propostaExecutivo : Bool
  deliberacaoDeliberativo : Bool
  numeroMaximoFixado : Bool
  imprescindivel : Bool          -- a)
  semMobilidade : Bool           -- b)
  encargosOrcamentados : Bool    -- c)
  deveresInformacao : Bool       -- d)
  reducaoMinima : Bool           -- e)

/-- Source: Lei 66-B/2012 [corpo] art. 66 n.º 2 (vigor 1900-01-01). The deliberative body, on the executive's proposal,
may authorise the competitions, fixing the maximum number, if a) to e) all hold. -/
def recruitmentAuthorised (r : LocalRecruitment) : Bool :=
  r.propostaExecutivo && r.deliberacaoDeliberativo && r.numeroMaximoFixado && r.imprescindivel && r.semMobilidade &&
    r.encargosOrcamentados && r.deveresInformacao && r.reducaoMinima

/-- Source: Lei 66-B/2012 [corpo] art. 66 n.º 1 (vigor 1900-01-01). A competition open to candidates without a prior
indefinite public-employment relationship is barred unless authorised under n.º 2; n.º 5: authorities under art. 67
follow that special rule instead (`none`). -/
def competitionAllowed (abrangidaArt67 abertoASemVinculo : Bool) (r : LocalRecruitment) : Option Bool :=
  if abrangidaArt67 then none else some (!abertoASemVinculo || recruitmentAuthorised r)

/-- The last day of the six months to homologate, passed from a Saturday, Sunday or holiday.

Source: Lei 66-B/2012 [corpo] art. 66 n.º 3 (vigor 1900-01-01); DL 442/1991 [anexo] art. 72
n.º 1 c) (vigor 2015-04-07). -/
def homologationDeadline (deliberacao : Date) : Date :=
  Date.ofDays (roll calendario.opn (addMonths deliberacao 6).toDays)

/-- The final list is homologated within six months of the authorising deliberation, or of its
grounded renewal (`renovacao` is the day of the renewal).

Source: Lei 66-B/2012 [corpo] art. 66 n.º 3 (vigor 1900-01-01). -/
def homologationOnTime (deliberacao homologacao : Date) (renovacao : Option Date) : Bool :=
  decide (homologacao ≤ homologationDeadline deliberacao) ||
    renovacao.any (fun r =>
      decide (r ≤ homologacao) && decide (homologacao ≤ homologationDeadline r))

/-- A deliberation of 14 January 2013: the six months end on Sunday, 14 July. A renewal of 1 July
gives until 2 January 2014, and no longer. -/
example : homologationDeadline ⟨2013, 1, 14⟩ = ⟨2013, 7, 15⟩ ∧
    [15, 16].map (fun d => homologationOnTime ⟨2013, 1, 14⟩ ⟨2013, 7, d⟩ none) = [true, false] ∧
    [2, 3].map (fun d => homologationOnTime ⟨2013, 1, 14⟩ ⟨2014, 1, d⟩ (some ⟨2013, 7, 1⟩)) =
      [true, false] := by
  decide +kernel

/-- Source: Lei 66-B/2012 [corpo] art. 66 n.º 4 (vigor 1900-01-01). Hires in breach are null and the State transfers are
cut by the amount spent on them. -/
def unlawfulHireTransferCut (lawful : Bool) (gasto : Cents) : Int := if lawful then 0 else gasto

/-- Source: Lei 66-B/2012 [corpo] art. 66 n.º 7 (vigor 1900-01-01). Recruitments are reported to DGAL by the end of the
month after each quarter (quarter `q` of year `y`). -/
def dgalReportDeadline (y q : Nat) : Date :=
  let m := 3 * q + 1
  passaFim (if m > 12 then ⟨y + 1, 1, 31⟩ else ⟨y, m, Date.daysInMonth y m⟩)

theorem dgal_q1_2013 : dgalReportDeadline 2013 1 = ⟨2013, 4, 30⟩ := by decide +kernel

theorem recruitment_needs_all (r : LocalRecruitment) (h : r.reducaoMinima = false) :
    competitionAllowed false true r = some false := by
  simp [competitionAllowed, recruitmentAuthorised, h]

end Law.Acts.Lei_66_B_2012.P027
