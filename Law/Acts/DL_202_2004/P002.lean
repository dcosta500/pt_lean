import Law.Common
import Law.Prazos.Auxiliares

/-!
# Decreto-Lei n.º 202/2004 (hunting regime) — batch 002

## Formalized
Arts. 69 (issue of the hunter's card), 71 (validity and renewal), 76 (insurance), 79 (firearms and ammunition),
80 (bow and crossbow), 84 (hunting dogs), 88 (hunting hours), 89 (hunting days), 90 (hunting methods: n.ºs 1 c), 2, 3, 4),
108 (dead specimens), 113 (population control), 117 (classified areas), 120 (ICN opinions), 121 (ICN opinion and
indemnity), 129 (seizure), 132 (investigation period), 133 (defence), 134 (proposal), 137 (coimas), 139 (split of
coimas), 148 (revenue), 157 (municipal hunting councils).

## Triaged (results/triage/DL_202_2004_002.jsonl)
Art. 135 (competence to apply coimas) and art. 136 (voluntary payment, only a pointer to Lei 173/99).

## Modelling choices and readings
* Counting. The diploma has no rule of its own and says "dias", never "úteis" or "seguidos".
  - Periods of an administrative procedure (art. 113 n.ºs 3 and 4, art. 117 n.ºs 3 to 5, art.
    120 n.ºs 2, 4 and 5, art. 121 n.º 1) are working days (`fimDiasUteis`, CPA art. 87 b), c),
    f)). The other reading, consecutive days, ends earlier.
  - A report or a claim outside it (art. 113 n.º 6, art. 129 n.º 4) runs in consecutive days or in
    months, and the end passes from a Sunday or holiday (Código Civil, arts. 279 e) and 296). For
    art. 129 n.º 4 the other reading passes it also from a Saturday, as in arts. 132 to 134.
  - Art. 69 n.ºs 2 and 3 end in the same way, because the applicant avoids them by paying. In the
    other reading they measure elapsed time and do not pass.
  - Art. 71 n.º 3: the exceptional renewal is requested in an administrative procedure, so the end
    also passes from a Saturday (CPA art. 87 f)). In the Código Civil reading it does not.
  - Arts. 132 to 134: art. 141 applies the Regime Geral das Contra-Ordenações, whose art. 41 n.º 1
    (DL 433/82) applies criminal procedure (CPP art. 104 n.º 1, CPC art. 138 n.º 2): the end also
    passes from a Saturday, with no judicial holidays, as the file is with the Administration. In
    the Código Civil reading a Saturday does not move it. The 15 days of art. 133 n.º 1 are counted
    one by one; in the reading of CC art. 279 d) they are two weeks.
  - The rule "Saturday, Sunday or holiday" is that of `Law.Prazos.passaFimNoRegisto`.
  - Durations and windows do not pass (art. 71 n.ºs 1 and 2, art. 89 n.º 2, art. 90 n.º 3, art.
    108 n.º 2, art. 157 n.º 4).
  Months and years end on the corresponding day (`Law.Prazos.addMonths`; `mesesAntes` counts them
  back). "Mais de três meses" and "decorridos cinco anos" are read as strictly after the last day,
  and "findo o qual" as from the day after it.
* Art. 113 n.º 3: silence counts only after the last day. In the reading of CPA art. 130 n.º 2 a
  notification sent up to the next working day is still in time.
* Art. 113 n.º 4: in a classified area the authorization needs a favourable opinion of the ICN
  (arts. 120 n.º 5 and 121 n.º 1), so an unfavourable one given in time also bars the tacit grant
  (`deferidoTacitamente`). In the other reading silence grants it in any case.
* Arts. 117 n.º 3, 120 and 121 n.º 1 ask for a "parecer favorável": the matter may be authorised
  with one, or once the period ends with no opinion given within it (`podeAutorizarComParecer`). An
  unfavourable opinion given in time bars it; a late one does not, although in another reading it
  still binds if it arrives before the decision.
* Art. 117 n.º 5: the suspended days are the working days after the request enters the DGRF, up to
  the day the reply enters the ICN (in another reading the day of the request too). Only a request
  made before the period ends suspends it, and an unanswered one keeps it suspended.
* These refuse an act dated before the event that starts the period, which the words exclude:
  `comunicacaoResultadoTempestiva` ("o resultado desta"), `remessaPAETempestiva` ("recebido o
  PAE") and `propostaTempestiva` ("Finda a instrução"). `defesaTempestiva` does not: an accused
  who answers before being notified is not worse off.
* Art. 132 n.º 2: an extension counts only with well-founded reasons and once granted.
* Facts left to other instruments or to judgment (portaria lists, "fundadas razões", conditions of art. 66 n.º 1 b) c),
  authorizations) are `Bool` inputs or parameters. Minimum amounts that a portaria may update (art. 76 n.º 3) and the
  daily kill limits (art. 108 n.º 5) are parameters.
* Time of day is in minutes since midnight; sunrise and sunset are parameters. Weekday: `Date.weekday` (0 = Monday).
* Art. 69 n.º 2 and n.º 3 are cumulative. In n.º 3 the "novo exame" replaces the old approval, and
  the three months and the five years then count from it.
* Art. 71 n.º 1: the card is valid to the 60th birthday and then in periods of five years; for a card issued after the
  60th birthday the text gives no rule, so no validity is computed (`none`).
* Art. 79 n.º 3: a cartridge is described by number of projectiles, pellet diameter (tenths of a millimetre; 4,5 mm = 45)
  and whether the pellets are lead. A hunt may be for minor game, major game or both (the prohibitions of b) and c) apply
  to each kind that is hunted). N.º 7 is an exception to b) only.
* Art. 79 n.º 6: the exception for "deslocações entre locais de espera distanciados de menos de 100 m" lifts the whole of
  n.º 5; the exception for the case in a hunting zone lifts only the "estojo ou bolsa" requirement ("e cadeado" is not
  mentioned in n.º 5 and is not modelled).
* Art. 80 n.º 1 c): "com menos de duas lâminas ... e com uma largura de corte inferior a 25 mm" is read literally (both).
  The disjunctive reading is also defined, and `leituras_80_divergem` gives the cases where they differ.
* Art. 88 n.º 1 b): "em período de lua cheia, de espera" is read as: major game may be hunted at any hour by approach, and by
  waiting only in full moon; c) the wild boar by both methods at any hour. N.º 2 adds a 16:00 limit and does not lift n.º 1.
* Art. 89 n.º 3 b): the modalities listed (falconry, fox with hounds, bow or crossbow) are read as
  having only Wednesdays and Saturdays that are not national holidays, not as having these in
  addition to the general days. "Não coincidentes com dia de feriado" is read as qualifying both
  weekdays; in the other reading it qualifies the Saturdays only, and they differ on a holiday
  Wednesday such as 10-6-2026.
* Art. 89 n.º 4 (elections) applies to managed and unmanaged land.
* Art. 90 n.º 3: the 15-day ban is read as covering the terrain to be driven; the 500 m strip is
  banned only on the days of the drive. "Desde que devidamente sinalizados" is read as a condition
  of both bans; in the other reading, of the strip only.
* Art. 137: each letter of n.º 1 is a constructor of `Alinea`; n.º 2 lists are transcribed as lists.
  The `tentativa`/`negligência` of n.º 4 are punishable and the diploma gives no reduction. DL
  433/82 art. 17 n.º 4, which applies through art. 141, limits negligence to half of the maximum
  when the law does not tell it apart from intent. Neither is modelled.
* Art. 139: integer percentages on cents with floor division for the first three shares; the State
  gets what is left, so no cent is lost (the text states no rounding rule).

## Findings
* `pc_inversao`, `pc_teto_nao_cobre_f`: depends on the reading. Art. 137 n.º 3 sets the maximum for
  legal persons at 22 400 EUR only for the «coimas definidas nas alíneas a), b), c), d) e e) do
  número anterior». Bracket f) (500 to 3 700 EUR, the highest minimum) is left out.
  - f) keeps the maximum of n.º 2 for legal persons too: the order of gravity is inverted, since an
    offence of bracket f) (e.g. n.º 1 a)) has a maximum of 3 700 EUR and one of bracket e) (e.g. n.º
    1 u)) 22 400 EUR. The same holds between two offences of the holders of hunting zones, n.º 1 i)
    (bracket f)) and j) (bracket a));
  - n.º 2 f) is the frame of individuals, and the general maximum for legal persons of DL 433/82
    art. 17 n.º 2 applies («Se o contrário não resultar de lei», 44 891,81 EUR): no inversion.

## Notes (not findings)
* `limite_100m_diverge`: withdrawn as a finding. Art. 79 n.º 6 exempts movements between waiting
  posts «distanciados de menos de 100 m» (firearms), and art. 80 n.º 3 those where the distance «não
  exceda 100 m» (bow and crossbow). They differ only at exactly 100 m
  (`limite_100m_so_diverge_em_100`), and they are two rules for different weapons: no situation is
  under both.
* `transporte_recolha_mais_grave`: not collecting empty cartridges (art. 79 n.º 4, n.º 1 o)) has a
  higher frame than using forbidden ammunition (art. 79 n.º 3, n.º 1 u)). Withdrawn as a finding:
  the order of gravity is a choice of the legislator, and no rule asks for another one.

## Left out
Art. 69 n.º 8 (portaria), art. 76 n.º 2 (portaria conditions), art. 84 n.º 5 beyond the registration flag, art. 90 n.º 1
a) b) d) e) f) g) h) i) (definitions of methods), art. 108 n.º 4 (marking "pode"), art. 113 n.º 5 and 7, art. 117 n.ºs 1 and 6,
art. 120 n.º 1, art. 121 n.º 2, art. 129 n.º 5 beyond the destination, art. 157 n.º 3 (composition fixed by despacho).
-/

namespace Law.Acts.DL_202_2004.P002

open Law
open Law.Prazos (addMonths mesesAntes calendario passaFim passaFimNoRegisto fimDoPrazo
  fimDiasUteis emFalta uteisEntre)

/-! ## Art. 69 — issue of the hunter's card -/

/-- Facts about an application for the issue of a hunter's card. -/
structure PedidoEmissao where
  aprovadoExame : Bool
  taxaPaga : Bool
  dataAprovacao : Date
  dataComunicacao : Date
  dataPagamento : Date
  mantemCondicoes : Bool       -- art. 66 n.º 1 b) and c) still met
  cumpreArt67n3 : Bool         -- art. 67 n.º 3 documents (adapted)
  novoExame : Option (Date × Date) -- approval and communication dates of a new exam

/-- The approval and communication dates of the exam that counts: a new one replaces the old.
Source: DL 202/2004 [decreto] art. 69 n.º 3 (vigor 1900-01-01). -/
def exameVigente (p : PedidoEmissao) : Date × Date :=
  p.novoExame.getD (p.dataAprovacao, p.dataComunicacao)

/-- Paid more than three months after the approval was communicated; the last day passes from a
Sunday or holiday. Source: DL 202/2004 [decreto] art. 69 n.º 2 (vigor 1900-01-01). -/
def maisDeTresMeses (p : PedidoEmissao) : Bool :=
  decide (passaFim (addMonths (exameVigente p).2 3) < p.dataPagamento)

/-- Five years over since the approval without the fee being paid.
Source: DL 202/2004 [decreto] art. 69 n.º 3 (vigor 1900-01-01). -/
def decorridosCincoAnos (p : PedidoEmissao) : Bool :=
  decide (passaFim (addMonths (exameVigente p).1 60) < p.dataPagamento)

/-- Fee and approval, with the proof of n.º 2 after a late payment and a new exam after five years.
Source: DL 202/2004 [decreto] art. 69 n.º 1 (vigor 1900-01-01). -/
def podeEmitirCarta (p : PedidoEmissao) : Bool :=
  p.taxaPaga
    && (p.aprovadoExame || p.novoExame.isSome)
    && !decorridosCincoAnos p
    && (!maisDeTresMeses p || (p.mantemCondicoes && p.cumpreArt67n3))

theorem sem_taxa_sem_carta (p : PedidoEmissao) (h : p.taxaPaga = false) : podeEmitirCarta p = false := by
  simp [podeEmitirCarta, h]

theorem cinco_anos_exigem_novo_exame (p : PedidoEmissao)
    (h5 : passaFim (addMonths p.dataAprovacao 60) < p.dataPagamento)
    (h : podeEmitirCarta p = true) : p.novoExame.isSome = true := by
  cases hn : p.novoExame with
  | none => simp [podeEmitirCarta, decorridosCincoAnos, exameVigente, hn, h5] at h
  | some e => rfl

theorem pagamento_pontual (p : PedidoEmissao) (ht : p.taxaPaga = true) (ha : p.aprovadoExame = true)
    (h3 : maisDeTresMeses p = false) (h5 : decorridosCincoAnos p = false) : podeEmitirCarta p = true := by
  simp [podeEmitirCarta, ht, ha, h3, h5]

/-- Approval of 2018 and fee paid on 2-3-2026: with no new exam there is no card; with one
communicated on 23-2-2026, the card is issued with no proof of the conditions. -/
example :
    let p : PedidoEmissao :=
      { aprovadoExame := true, taxaPaga := true, dataAprovacao := ⟨2018, 2, 26⟩,
        dataComunicacao := ⟨2018, 3, 5⟩, dataPagamento := ⟨2026, 3, 2⟩,
        mantemCondicoes := false, cumpreArt67n3 := false, novoExame := none }
    podeEmitirCarta p = false ∧
      podeEmitirCarta { p with novoExame := some (⟨2026, 2, 16⟩, ⟨2026, 2, 23⟩) } = true := by
  decide +kernel

/-- Three months from 7-3-2026 end on a Sunday: a payment on Monday, 8 June, is not late. -/
example :
    let p : PedidoEmissao :=
      { aprovadoExame := true, taxaPaga := true, dataAprovacao := ⟨2026, 3, 2⟩,
        dataComunicacao := ⟨2026, 3, 7⟩, dataPagamento := ⟨2026, 6, 8⟩,
        mantemCondicoes := false, cumpreArt67n3 := false, novoExame := none }
    maisDeTresMeses p = false ∧
      maisDeTresMeses { p with dataPagamento := ⟨2026, 6, 9⟩ } = true := by
  decide +kernel

/-- Source: DL 202/2004 [decreto] art. 69 n.º 4 (vigor 1900-01-01). The card issued by the ICNF shows number, holder's name, birth date and civil identification number, and issue and validity dates. -/
structure Carta where
  numero : String
  nome : String
  nascimento : Option Date
  numeroIdCivil : String
  emissao : Option Date
  validade : Option Date

/-- Source: DL 202/2004 [decreto] art. 69 n.º 4 (vigor 1900-01-01). All the mandatory contents are present. -/
def Carta.completa (c : Carta) : Bool :=
  c.numero != "" && c.nome != "" && c.nascimento.isSome && c.numeroIdCivil != "" && c.emissao.isSome && c.validade.isSome

/-- Source: DL 202/2004 [decreto] art. 69 n.º 6 (vigor 1900-01-01). The receipt of seizure or surrender replaces the card only while the holder keeps the legal conditions to hunt. -/
def reciboSubstituiCarta (reciboEmitido mantemCondicoes : Bool) : Bool := reciboEmitido && mantemCondicoes

/-- Source: DL 202/2004 [decreto] art. 69 n.º 7 (vigor 1900-01-01). The ICNF may issue a replacement slip to an approved applicant who paid the fee (n.ºs 1-2) or to a holder whose card was lost or destroyed. -/
def podeGuiaSubstituicao (aprovadoQuePagou titularExtraviouOuInutilizou : Bool) : Bool :=
  aprovadoQuePagou || titularExtraviouOuInutilizou

theorem recibo_sem_condicoes (r : Bool) : reciboSubstituiCarta r false = false := by simp [reciboSubstituiCarta]

/-! ## Art. 71 — validity and renewal -/

/-- Source: DL 202/2004 [decreto] art. 71 n.º 1 (vigor 2015-08-26). Validity to the 60th birthday for a card issued on or before it (no rule in the text for a later issue, hence `none`). -/
def validadeInicial (nascimento emissao : Date) : Option Date :=
  let sessenta := addMonths nascimento 720
  if emissao ≤ sessenta then some sessenta else none

/-- Source: DL 202/2004 [decreto] art. 71 n.º 1 (vigor 2015-08-26). Validity end after `k` renewals: the 60th birthday plus `k` periods of five years. -/
def validadeAposRenovacoes (nascimento : Date) (k : Nat) : Date := addMonths nascimento (720 + 60 * k)

/-- Position of a day relative to the validity end of the card. -/
inductive FaseRenovacao
  | valida          -- before the 12-month window
  | janelaOrdinaria -- in the 12 months before the end
  | excepcional     -- within five years after the end
  | caducada        -- more than five years after the end
  deriving DecidableEq, Repr

/-- Ordinary renewal in the 12 months before the end of validity; exceptional renewal within five
years after it, to the next working day, on pain of lapse.
Source: DL 202/2004 [decreto] art. 71 n.º 2 e n.º 3 (vigor 2015-08-26). -/
def faseRenovacao (fimValidade hoje : Date) : FaseRenovacao :=
  if hoje < mesesAntes fimValidade 12 then .valida
  else if hoje ≤ fimValidade then .janelaOrdinaria
  else if hoje ≤ passaFimNoRegisto (addMonths fimValidade 60) then .excepcional
  else .caducada

/-- Validity ended on 31-5-2021: the five years end on a Sunday, so 1 June 2026 is in time. -/
example : [1, 2].map (fun d => faseRenovacao ⟨2021, 5, 31⟩ ⟨2026, 6, d⟩) =
    [.excepcional, .caducada] := by
  decide +kernel

/-- Source: DL 202/2004 [decreto] art. 71 n.º 4 (vigor 2015-08-26). Renewal requires the conditions of art. 66 n.º 1 b) and c) and the documents of art. 67 n.º 3 (adapted), in the window of n.º 2 or n.º 3. -/
def podeRenovar (fimValidade hoje : Date) (condicoes documentos : Bool) : Bool :=
  (faseRenovacao fimValidade hoje == .janelaOrdinaria || faseRenovacao fimValidade hoje == .excepcional)
    && condicoes && documentos

theorem caducada_nao_renova (fim hoje : Date) (c d : Bool) (h : faseRenovacao fim hoje = .caducada) :
    podeRenovar fim hoje c d = false := by
  simp [podeRenovar, h]

theorem exemplo_validade_60 :
    validadeInicial ⟨1970, 5, 10⟩ ⟨2020, 1, 1⟩ = some ⟨2030, 5, 10⟩ := by decide

theorem sem_validade_apos_60 : validadeInicial ⟨1950, 5, 10⟩ ⟨2020, 1, 1⟩ = none := by decide

/-! ## Art. 76 — insurance -/

/-- Source: DL 202/2004 [decreto] art. 76 n.º 1 (vigor 2015-08-26). Original minimum civil-liability cover, 100 000 EUR, in cents. -/
def seguroMinimoOriginal : Int := 10000000

/-- Source: DL 202/2004 [decreto] art. 76 n.º 1 e n.º 3 (vigor 2015-08-26). A hunter needs a civil-liability policy covering at least the minimum (100 000 EUR unless updated by portaria, n.º 3). -/
def seguroCacadorValido (minimo montante : Int) (contratado : Bool) : Bool :=
  contratado && decide (minimo ≤ montante)

/-- Source: DL 202/2004 [decreto] art. 76 n.º 2 (vigor 2015-08-26). The entity responsible for a montaria, batida or largada must have a policy on the conditions set by portaria. -/
def seguroEntidadeValido (contratado condicoesPortariaCumpridas : Bool) : Bool :=
  contratado && condicoesPortariaCumpridas

theorem seguro_original_99999 : seguroCacadorValido seguroMinimoOriginal 9999999 true = false := by decide

theorem seguro_mais_alto_serve (m a b : Int) (h : a ≤ b) (hv : seguroCacadorValido m a true = true) :
    seguroCacadorValido m b true = true := by
  simp only [seguroCacadorValido, Bool.true_and, decide_eq_true_eq] at *
  omega

/-! ## Art. 79 — firearms and ammunition -/

/-- A cartridge: number of projectiles, pellet diameter in tenths of a millimetre, lead or not. -/
structure Cartucho where
  projeteis : Nat
  diametroDecimmm : Nat
  chumbo : Bool

/-- Context of the hunt. -/
structure CacaCtx where
  cacaMenor : Bool
  cacaMaior : Bool
  zonaHumida : Bool
  raposaOuSacaRabos : Bool
  montariaOuBatidaMaiorOrdenado : Bool

/-- Source: DL 202/2004 [decreto] art. 79 n.º 1 (vigor 2018-04-12). Only firearms classified as hunting weapons may be used. -/
def armaPermitida (classificadaDeCaca : Bool) : Bool := classificadaDeCaca

/-- Source: DL 202/2004 [decreto] art. 79 n.º 2 (vigor 2018-04-12). A semi-automatic weapon may be used only if it cannot hold more than three rounds. -/
def semiautomaticaPermitida (capacidade : Nat) : Bool := decide (capacidade ≤ 3)

/-- Source: DL 202/2004 [decreto] art. 79 n.º 3 e n.º 7 (vigor 2018-04-12). The cartridge is forbidden: a) multiple projectiles over 4,5 mm; b) a single projectile in minor game (except n.º 7: fox and saca-rabos in major-game montarias and batidas on managed land); c) multiple projectiles in major game; d) multiple lead projectiles in wetlands. -/
def cartuchoProibido (c : Cartucho) (x : CacaCtx) : Bool :=
  (decide (1 < c.projeteis) && decide (45 < c.diametroDecimmm))
  || (x.cacaMenor && decide (c.projeteis = 1)
        && !(x.raposaOuSacaRabos && x.montariaOuBatidaMaiorOrdenado))
  || (x.cacaMaior && decide (1 < c.projeteis))
  || (x.zonaHumida && decide (1 < c.projeteis) && c.chumbo)

/-- Source: DL 202/2004 [decreto] art. 79 n.º 4 (vigor 2018-04-12). Empty cartridges must be collected after use. -/
def recolhaCumprida (recolheu : Bool) : Bool := recolheu

/-- Source: DL 202/2004 [decreto] art. 79 n.º 5 e n.º 6 (vigor 2018-04-12). Outside hunting, a hunting firearm may be carried only unloaded and in a case or bag; exceptions: moves between waiting posts under 100 m (all of n.º 5), and moves within a hunting zone (the case/bag requirement). -/
def transporteArmaPermitido (descarregada acondicionada : Bool) (distanciaEntreEsperas : Option Nat)
    (dentroZonaCaca : Bool) : Bool :=
  let entreEsperas := match distanciaEntreEsperas with
    | some d => decide (d < 100)
    | none => false
  entreEsperas || (descarregada && (acondicionada || dentroZonaCaca))

/-- Source: DL 202/2004 [decreto] art. 80 n.º 3 (vigor 1900-01-01). Moves between waiting posts at a distance not exceeding 100 m are exempt from the case requirement for bows. -/
def transporteArcoPermitido (acondicionado : Bool) (distanciaEntreEsperas : Option Nat) : Bool :=
  let entreEsperas := match distanciaEntreEsperas with
    | some d => decide (d ≤ 100)
    | none => false
  acondicionado || entreEsperas

/-- At exactly 100 m the exemption for firearms (art. 79 n.º 6) does not apply and that for bows
(art. 80 n.º 3) does. Not a finding: they are rules for different weapons. -/
theorem limite_100m_diverge :
    transporteArmaPermitido false false (some 100) false = false
    ∧ transporteArcoPermitido false (some 100) = true := by decide

theorem limite_100m_so_diverge_em_100 (d : Nat) (h : d ≠ 100) :
    transporteArmaPermitido false false (some d) false = transporteArcoPermitido false (some d) := by
  simp only [transporteArmaPermitido, transporteArcoPermitido]
  by_cases h1 : d < 100
  · have : d ≤ 100 := by omega
    simp [h1, this]
  · have : ¬ d ≤ 100 := by omega
    simp [h1, this]

/-- Major game: any multiple-projectile cartridge is forbidden, so the diameter rule of a) adds nothing there. -/
theorem maior_so_projetil_unico (c : Cartucho) (hmult : 1 < c.projeteis) (x : CacaCtx) (h : x.cacaMaior = true) :
    cartuchoProibido c x = true := by
  simp [cartuchoProibido, h, hmult]

/-- Minor game, dry land, no exception: the only allowed cartridges are multi-projectile ones of at most 4,5 mm. -/
theorem menor_so_multiplos_finos (c : Cartucho) (hpos : 0 < c.projeteis) :
    cartuchoProibido c ⟨true, false, false, false, false⟩ = false ↔ (1 < c.projeteis ∧ c.diametroDecimmm ≤ 45) := by
  unfold cartuchoProibido
  simp
  omega

theorem bala_raposa_batida : cartuchoProibido ⟨1, 80, false⟩ ⟨true, false, false, true, true⟩ = false := by decide

theorem bala_outra_especie : cartuchoProibido ⟨1, 80, false⟩ ⟨true, false, false, false, true⟩ = true := by decide

theorem zagalote_sempre_proibido (c : Cartucho) (h1 : 1 < c.projeteis) (h2 : 45 < c.diametroDecimmm) (x : CacaCtx) :
    cartuchoProibido c x = true := by
  simp [cartuchoProibido, h1, h2]

/-! ## Art. 80 — bow and crossbow -/

/-- An arrow or bolt. -/
structure Flecha where
  envenenada : Bool
  aceleraCaptura : Bool
  explosivaBarbelaOuFarpa : Bool
  laminas : Nat
  larguraCorteMm : Nat

/-- Source: DL 202/2004 [decreto] art. 80 n.º 1 (vigor 1900-01-01). Forbidden arrows: poisoned or carrying a capture-accelerating product, explosive-tipped, barbed or with a harpoon, and (major game) fewer than two blades and a cutting width under 25 mm (literal reading: both). -/
def flechaProibida (f : Flecha) (cacaMaior : Bool) : Bool :=
  f.envenenada || f.aceleraCaptura || f.explosivaBarbelaOuFarpa
  || (cacaMaior && decide (f.laminas < 2) && decide (f.larguraCorteMm < 25))

/-- Source: DL 202/2004 [decreto] art. 80 n.º 1 c) (vigor 1900-01-01). Alternative (disjunctive) reading of the major-game condition. -/
def flechaProibidaOu (f : Flecha) (cacaMaior : Bool) : Bool :=
  f.envenenada || f.aceleraCaptura || f.explosivaBarbelaOuFarpa
  || (cacaMaior && (decide (f.laminas < 2) || decide (f.larguraCorteMm < 25)))

/-- The two readings of art. 80 n.º 1 c) differ exactly when exactly one of the two weaknesses holds (and nothing else is forbidden). -/
theorem leituras_80_divergem (f : Flecha) (h1 : f.envenenada = false) (h2 : f.aceleraCaptura = false)
    (h3 : f.explosivaBarbelaOuFarpa = false) :
    flechaProibida f true ≠ flechaProibidaOu f true ↔
      (f.laminas < 2 ∧ 25 ≤ f.larguraCorteMm) ∨ (2 ≤ f.laminas ∧ f.larguraCorteMm < 25) := by
  simp only [flechaProibida, flechaProibidaOu, h1, h2, h3]
  by_cases a : f.laminas < 2 <;> by_cases b : f.larguraCorteMm < 25 <;> simp [a, b] <;> omega

/-! ## Art. 84 — hunting dogs -/

/-- Hunting process relevant for the limits of art. 84. -/
inductive ProcessoCaes
  | batida | coelhoBravoOutro | raposaCorricao | lebreCorricao | outro
  deriving DecidableEq, Repr

/-- Source: DL 202/2004 [decreto] art. 84 n.º 1 (vigor 2018-04-12). Dogs per hunter in minor game (`none` = unlimited): 2, unlimited in batida, 10 for rabbit outside batida on unmanaged land, the owner's figure on managed land, 50 for fox on foot with hounds. -/
def limiteCaesCacador (cacaMenor : Bool) (p : ProcessoCaes) (ordenado : Bool) (limiteEntidade : Nat) : Option Nat :=
  if !cacaMenor then none else
  match p with
  | .batida => none
  | .coelhoBravoOutro => if ordenado then some limiteEntidade else some 10
  | .raposaCorricao => some 50
  | _ => some 2

/-- Source: DL 202/2004 [decreto] art. 84 n.º 1 (vigor 2018-04-12). Dogs per group of hunters in minor game (`none` = unlimited): 10 in general, with the same exceptions. -/
def limiteCaesGrupo (cacaMenor : Bool) (p : ProcessoCaes) (ordenado : Bool) (limiteEntidade : Nat) : Option Nat :=
  if !cacaMenor then none else
  match p with
  | .batida => none
  | .coelhoBravoOutro => if ordenado then some limiteEntidade else some 10
  | .raposaCorricao => some 50
  | _ => some 10

/-- A number respects an optional limit. -/
def respeita (lim : Option Nat) (n : Nat) : Bool :=
  match lim with
  | none => true
  | some k => decide (n ≤ k)

/-- Source: DL 202/2004 [decreto] art. 84 n.º 1 (vigor 2018-04-12). Hunter and group respect their dog limits. -/
def caesDentroDosLimites (cacaMenor : Bool) (p : ProcessoCaes) (ordenado : Bool) (limEnt : Nat)
    (caesDoCacador caesDoGrupo : Nat) : Bool :=
  respeita (limiteCaesCacador cacaMenor p ordenado limEnt) caesDoCacador
  && respeita (limiteCaesGrupo cacaMenor p ordenado limEnt) caesDoGrupo

/-- Source: DL 202/2004 [decreto] art. 84 n.º 2 (vigor 2018-04-12). Greyhounds only in hare hunting with hounds on foot. -/
def galgosPermitidos (p : ProcessoCaes) : Bool := decide (p = .lebreCorricao)

/-- Source: DL 202/2004 [decreto] art. 84 n.º 3 (vigor 2018-04-12). In hare hunting on foot with hounds: at most two search dogs and two greyhounds released at each specimen. -/
def lebreCorricaoValida (caesBusca galgosPorExemplar : Nat) : Bool :=
  decide (caesBusca ≤ 2) && decide (galgosPorExemplar ≤ 2)

/-- Source: DL 202/2004 [decreto] art. 84 n.º 4 e n.º 5 (vigor 2018-04-12). Montarias and jumping hunts have no dog limit, but montarias use only major-game packs; major-game packs and their handlers must be registered with the ICNF. -/
def montariaCaesValidos (soMatilhasCacaMaior : Bool) : Bool := soMatilhasCacaMaior

/-- Source: DL 202/2004 [decreto] art. 84 n.º 5 (vigor 2018-04-12). Registration of the major-game pack dogs and handlers is mandatory. -/
def registoMatilhaValido (caesRegistados matilheiroRegistado : Bool) : Bool := caesRegistados && matilheiroRegistado

theorem batida_sem_limite (m : Bool) (o : Bool) (l n : Nat) :
    limiteCaesCacador m .batida o l = none ∧ limiteCaesGrupo m .batida o l = none := by
  cases m <;> simp [limiteCaesCacador, limiteCaesGrupo]

theorem coelho_nao_ordenado_dez (n : Nat) (hn : n ≤ 10) (l : Nat) :
    caesDentroDosLimites true .coelhoBravoOutro false l n n = true := by
  simp [caesDentroDosLimites, limiteCaesCacador, limiteCaesGrupo, respeita, hn]

theorem regra_geral_individual_menor_que_coelho :
    limiteCaesCacador true .outro false 0 = some 2 ∧ limiteCaesCacador true .coelhoBravoOutro false 0 = some 10 := by decide

theorem galgo_so_lebre (p : ProcessoCaes) : galgosPermitidos p = true ↔ p = .lebreCorricao := by
  simp [galgosPermitidos]

/-! ## Art. 88 — hunting hours -/

/-- Species groups relevant for the hours of art. 88. -/
inductive EspecieHora
  | pato | pombosTordosEstorninho | javali | cacaMaiorOutra | outra
  deriving DecidableEq, Repr

/-- Hunting process relevant for the hours of art. 88. -/
inductive ProcessoHora
  | aproximacao | espera | outro
  deriving DecidableEq, Repr

/-- Source: DL 202/2004 [decreto] art. 88 n.º 1 (vigor 2024-10-16). Hunting only between sunrise and sunset, except a) ducks by waiting within 100 m of water, one hour before sunrise to one hour after sunset, b) major game by approach and, in full moon, by waiting, c) wild boar by approach and waiting. Minutes since midnight. -/
def jornadaGeralPermitida (nascer por t : Nat) (e : EspecieHora) (p : ProcessoHora) (luaCheia aguaAte100m : Bool) : Bool :=
  (decide (nascer ≤ t) && decide (t ≤ por))
  || (decide (e = .pato) && decide (p = .espera) && aguaAte100m && decide (nascer ≤ t + 60) && decide (t ≤ por + 60))
  || ((decide (e = .javali) || decide (e = .cacaMaiorOutra))
      && (decide (p = .aproximacao) || (decide (p = .espera) && luaCheia)))
  || (decide (e = .javali) && (decide (p = .aproximacao) || decide (p = .espera)))

/-- Source: DL 202/2004 [decreto] art. 88 n.º 2 (vigor 2024-10-16). Pigeons, thrushes and spotted starlings (hunting and possession in the hunt) only from sunrise to 16:00, except at passage places identified by edital (unmanaged land) or authorized in an edital (hunting zones). -/
def jornadaPombosPermitida (nascer t : Nat) (localPassagemEdital : Bool) : Bool :=
  localPassagemEdital || (decide (nascer ≤ t) && decide (t ≤ 960))

/-- Source: DL 202/2004 [decreto] art. 88 n.º 1 e n.º 2 (vigor 2024-10-16). Overall permission: n.º 1 for everyone, and n.º 2 in addition for pigeons, thrushes and starlings. -/
def jornadaPermitida (nascer por t : Nat) (e : EspecieHora) (p : ProcessoHora) (luaCheia aguaAte100m localPassagem : Bool) : Bool :=
  jornadaGeralPermitida nascer por t e p luaCheia aguaAte100m
  && (decide (e ≠ .pombosTordosEstorninho) || jornadaPombosPermitida nascer t localPassagem)

theorem javali_de_noite :
    jornadaPermitida 420 1080 120 .javali .espera false false false = true := by decide

theorem veado_de_noite_so_com_lua :
    jornadaPermitida 420 1080 120 .cacaMaiorOutra .espera false false false = false
    ∧ jornadaPermitida 420 1080 120 .cacaMaiorOutra .espera true false false = true := by decide

theorem pombos_depois_das_16 (nascer por t : Nat) (h : 960 < t) (p : ProcessoHora) (l a : Bool) :
    jornadaPermitida nascer por t .pombosTordosEstorninho p l a false = false := by
  simp only [jornadaPermitida, jornadaPombosPermitida]
  have : ¬ t ≤ 960 := by omega
  simp [this, jornadaGeralPermitida]

theorem patos_espera_hora_extra (nascer por : Nat) (h : 60 ≤ nascer) (hp : nascer ≤ por) :
    jornadaPermitida nascer por (nascer - 60) .pato .espera false true false = true := by
  simp only [jornadaPermitida, jornadaGeralPermitida]
  have h1 : nascer ≤ nascer - 60 + 60 := by omega
  have h2 : nascer - 60 ≤ por + 60 := by omega
  simp [h1, h2]

/-! ## Art. 89 — hunting days -/

/-- Type of managed hunting zone. -/
inductive Zona
  | zca | zcm | zcn | zct
  deriving DecidableEq, Repr

/-- Kind of game for the hunting days of managed land. -/
inductive CategoriaDia
  | cacaMaior | menorSedentaria | menorMigratoria
  deriving DecidableEq, Repr

/-- Hunting modality on unmanaged land for art. 89 n.º 3. -/
inductive ModalidadeNO
  | geral | batidaRaposaOuJavali | cetraria | corricaoRaposa | arcoOuBesta
  deriving DecidableEq, Repr

/-- Weekday numbers (`Date.weekday`, 0 = Monday). -/
def quarta : Nat := 2
def quinta : Nat := 3
def sabado : Nat := 5
def domingo : Nat := 6

/-- Source: DL 202/2004 [decreto] art. 89 n.º 1 (vigor 2005-11-29). Hunting days on managed land. `noPlano`: the day is one the management or exploitation plan provides (major game; ZCT small game) or one of the three weekly days of the plan (ZCT, migratory); `diaEscolha`: the zone's chosen extra day. -/
def diaCacaOrdenado (cat : CategoriaDia) (z : Zona) (d : Date) (feriado noPlano diaEscolha : Bool) : Bool :=
  let comum := decide (d.weekday = quinta) || decide (d.weekday = domingo) || feriado || diaEscolha
  match cat with
  | .cacaMaior => noPlano
  | .menorSedentaria => if z = .zct then noPlano else comum
  | .menorMigratoria => if z = .zct then feriado || noPlano else comum

/-- Source: DL 202/2004 [decreto] art. 89 n.º 2 (vigor 2005-11-29). The choice may be changed once per season by communication to the DGRF, effective five days after receipt. -/
def alteracaoEscolhaPermitida (alteracoesNaEpoca : Nat) : Bool := decide (alteracoesNaEpoca = 0)

/-- Source: DL 202/2004 [decreto] art. 89 n.º 2 (vigor 2005-11-29). Date from which the changed choice has effect. -/
def efeitoAlteracao (recepcao : Date) : Date := recepcao.addDays 5

/-- Source: DL 202/2004 [decreto] art. 89 n.º 3 (vigor 2005-11-29). Hunting days on unmanaged land: Thursdays, Sundays and national holidays; Saturdays too for the fox/boar batida of art. 105 n.º 2 in January and February; falconry, fox with hounds and bow or crossbow only Wednesdays and Saturdays that are not national holidays. -/
def diaCacaNaoOrdenado (m : ModalidadeNO) (d : Date) (feriado : Bool) : Bool :=
  let comum := decide (d.weekday = quinta) || decide (d.weekday = domingo) || feriado
  match m with
  | .geral => comum
  | .batidaRaposaOuJavali => comum || (decide (d.weekday = sabado) && decide (d.m ≤ 2))
  | _ => (decide (d.weekday = quarta) || decide (d.weekday = sabado)) && !feriado

/-- Source: DL 202/2004 [decreto] art. 89 n.º 4 (vigor 2005-11-29). Hunting is forbidden on days of national elections or referendums, and of local ones in the area of the municipality concerned. -/
def diaDeEleicaoProibido (nacional localNaArea : Bool) : Bool := nacional || localNaArea

/-- Source: DL 202/2004 [decreto] art. 89 n.º 3 e n.º 4 (vigor 2005-11-29). Hunting allowed on unmanaged land on a given day: a hunting day and no election. -/
def podeCacarNaoOrdenado (m : ModalidadeNO) (d : Date) (feriado nacional localNaArea : Bool) : Bool :=
  diaCacaNaoOrdenado m d feriado && !diaDeEleicaoProibido nacional localNaArea

/-- A hunting day on managed land with no election or referendum.
Source: DL 202/2004 [decreto] art. 89 n.º 1 e n.º 4 (vigor 2005-11-29). -/
def podeCacarOrdenado (cat : CategoriaDia) (z : Zona) (d : Date)
    (feriado noPlano diaEscolha nacional localNaArea : Bool) : Bool :=
  diaCacaOrdenado cat z d feriado noPlano diaEscolha && !diaDeEleicaoProibido nacional localNaArea

theorem eleicao_prevalece (m : ModalidadeNO) (d : Date) (f l : Bool) :
    podeCacarNaoOrdenado m d f true l = false := by simp [podeCacarNaoOrdenado, diaDeEleicaoProibido]

/-- The falconer, hound-fox and bow hunter lose Thursdays and Sundays (reading of n.º 3 b)). 2026-12-17 is a Thursday. -/
theorem cetraria_nao_quinta :
    diaCacaNaoOrdenado .cetraria ⟨2026, 12, 17⟩ false = false
    ∧ diaCacaNaoOrdenado .geral ⟨2026, 12, 17⟩ false = true := by decide

theorem sabado_batida_inverno :
    diaCacaNaoOrdenado .batidaRaposaOuJavali ⟨2026, 1, 3⟩ false = true
    ∧ diaCacaNaoOrdenado .batidaRaposaOuJavali ⟨2026, 3, 7⟩ false = false := by decide

/-- Thursday, 17 December 2026, on a ZCA: an election takes the day away. -/
example : [false, true].map (fun eleicao =>
      podeCacarOrdenado .menorSedentaria .zca ⟨2026, 12, 17⟩ false false false eleicao false) =
    [true, false] := by
  decide

/-- Wednesday, 10 June 2026, a national holiday: no falconry in the reading taken. -/
example : diaCacaNaoOrdenado .cetraria ⟨2026, 6, 10⟩ true = false := by decide

theorem alteracao_unica : alteracaoEscolhaPermitida 0 = true ∧ alteracaoEscolhaPermitida 1 = false := by decide

/-! ## Art. 90 — methods -/

/-- Source: DL 202/2004 [decreto] art. 90 n.º 1 c) (vigor 2018-04-12). In a batida, dogs may help in minor game, and are not used in major game. -/
def batidaCaesPermitidos (cacaMaior comCaes : Bool) : Bool := !(cacaMaior && comCaes)

/-- Source: DL 202/2004 [decreto] art. 90 n.º 2 (vigor 2018-04-12). Unmanaged land, jumping hunt: at most five hunters per group or line, and at least 150 m between lines. -/
def saltoNaoOrdenadoValido (cacadoresPorLinha distanciaEntreLinhas : Nat) : Bool :=
  decide (cacadoresPorLinha ≤ 5) && decide (150 ≤ distanciaEntreLinhas)

/-- On signposted unmanaged land to be driven (batida or montaria) hunting is forbidden in the 15
days before the drive. Source: DL 202/2004 [decreto] art. 90 n.º 3 (vigor 2018-04-12). -/
def proibidoCacarNoTerreno (dataBatida dataCaca : Date) (sinalizado : Bool) : Bool :=
  sinalizado && decide (dataBatida.toDays ≤ dataCaca.toDays + 15) && decide (dataCaca.toDays < dataBatida.toDays)

/-- Source: DL 202/2004 [decreto] art. 90 n.º 3 (vigor 2018-04-12). Hunting forbidden in the 500 m strip around the terrain on the day of the drive. -/
def proibidoCacarNaFaixa (diaDaBatida : Bool) (distanciaAoTerrenoM : Nat) (sinalizado : Bool) : Bool :=
  sinalizado && diaDaBatida && decide (distanciaAoTerrenoM ≤ 500)

/-- Source: DL 202/2004 [decreto] art. 90 n.º 4 (vigor 2018-04-12). Driving game from one terrain to another is forbidden unless in an authorized batida or montaria. -/
def conducaoDeCacaPermitida (intencional batidaOuMontariaAutorizada : Bool) : Bool :=
  !intencional || batidaOuMontariaAutorizada

theorem quinze_dias_exatos :
    proibidoCacarNoTerreno ⟨2026, 12, 20⟩ ⟨2026, 12, 5⟩ true = true
    ∧ proibidoCacarNoTerreno ⟨2026, 12, 20⟩ ⟨2026, 12, 4⟩ true = false := by decide

/-! ## Art. 108 — dead specimens -/

/-- Source: DL 202/2004 [decreto] art. 108 n.º 1 (vigor 2018-04-12). Trade, possession, transport and display for sale are limited to the specimens identified by portaria. -/
def especimePermitidoComercio (identificadoEmPortaria : Bool) : Bool := identificadoEmPortaria

/-- Source: DL 202/2004 [decreto] art. 108 n.º 2 e n.º 3 (vigor 2018-04-12). Transport, trade, transfer and display for sale only during the hunting season and the five days after, except under other legislation (a) or by the hunter himself abroad with proof of origin (b). -/
def transporteOuComercioPermitido (inicioPeriodo fimPeriodo hoje : Date) (excecaoLegislacao excecaoCacadorNoEstrangeiro : Bool) : Bool :=
  (decide (inicioPeriodo ≤ hoje) && decide (hoje ≤ fimPeriodo.addDays 5))
  || excecaoLegislacao || excecaoCacadorNoEstrangeiro

/-- Source: DL 202/2004 [decreto] art. 108 n.º 5 e n.º 6 (vigor 2018-04-12). Daily carrying limit: the daily kill limit, or on consecutive hunting days the sum of the daily limits. -/
def limiteTransporte (diasConsecutivos : Bool) (limiteHoje : Nat) (limitesDosDias : List Nat) : Nat :=
  if diasConsecutivos then limitesDosDias.sum else limiteHoje

/-- Source: DL 202/2004 [decreto] art. 108 n.º 5 (vigor 2018-04-12). The quantity carried does not exceed the limit. -/
def transporteDentroDoLimite (diasConsecutivos : Bool) (limiteHoje : Nat) (limitesDosDias : List Nat) (qtd : Nat) : Bool :=
  decide (qtd ≤ limiteTransporte diasConsecutivos limiteHoje limitesDosDias)

/-- Source: DL 202/2004 [decreto] art. 108 n.º 7 (vigor 2018-04-12). Specimens killed on non-permitted days or in larger numbers on unmanaged land need a transport guide issued by the entity managing the zone or training field. -/
def exigeGuiaTransporte (abatidoEmDiaNaoPermitido quantidadeSuperior : Bool) : Bool :=
  abatidoEmDiaNaoPermitido || quantidadeSuperior

theorem consecutivos_nao_reduzem (l : List Nat) (h : l.sum ≥ 3) :
    transporteDentroDoLimite true 3 l 3 = true := by
  simp [transporteDentroDoLimite, limiteTransporte]
  omega

theorem periodo_mais_cinco_dias :
    transporteOuComercioPermitido ⟨2026, 10, 1⟩ ⟨2027, 2, 28⟩ ⟨2027, 3, 5⟩ false false = true
    ∧ transporteOuComercioPermitido ⟨2026, 10, 1⟩ ⟨2027, 2, 28⟩ ⟨2027, 3, 6⟩ false false = false := by decide

/-! ## Art. 113 — population control -/

/-- Working days the DGRF has to decide: 5, or 10 in classified areas.
Source: DL 202/2004 [decreto] art. 113 n.º 3 e n.º 4 (vigor 1900-01-01). -/
def prazoDecisaoCorrecao (areaClassificada : Bool) : Nat := if areaClassificada then 10 else 5

/-- An opinion of the ICN: the day it was given and whether it is favourable. -/
structure Parecer where
  data : Date
  favoravel : Bool

/-- Source: DL 202/2004 [decreto] art. 120 n.º 5 e art. 121 n.º 1 (vigor 2005-11-29). Working days
for the ICN opinion on the authorizations of art. 113 n.º 2. -/
def prazoParecerCorrecao : Nat := 5

/-- Deemed granted once the period ends with no decision, `decisao` being its date; a later decision
does not undo it. In a classified area `icn` holds the day the ICN received the request and its
opinion: an unfavourable one, given in its period and in that of the DGRF, bars the grant.
Source: DL 202/2004 [decreto] art. 113 n.º 3 e n.º 4 (vigor 1900-01-01), art. 121 n.º 1 (vigor
2005-11-29). -/
def deferidoTacitamente (pedido hoje : Date) (areaClassificada : Bool)
    (decisao : Option Date) (icn : Option (Date × Parecer)) : Bool :=
  let fim := fimDiasUteis pedido (prazoDecisaoCorrecao areaClassificada)
  emFalta fim hoje decisao && !(areaClassificada && icn.any fun (recebido, parecer) =>
    !parecer.favoravel && decide (parecer.data ≤ fim) &&
      decide (parecer.data ≤ fimDiasUteis recebido prazoParecerCorrecao))

/-- Source: DL 202/2004 [decreto] art. 113 n.º 1 e n.º 2 (vigor 1900-01-01). A correction action needs a legitimate aim (damage or public health and safety) and the DGRF's authorization (express or tacit). -/
def correcaoPermitida (finalidadeLegitima autorizada : Bool) : Bool := finalidadeLegitima && autorizada

/-- The result is reported within 30 days of the end of the action; the last day passes from a
Sunday or holiday. Source: DL 202/2004 [decreto] art. 113 n.º 6 (vigor 1900-01-01). -/
def comunicacaoResultadoTempestiva (fimAcao comunicacao : Date) : Bool :=
  decide (fimAcao ≤ comunicacao) && decide (comunicacao ≤ fimDoPrazo fimAcao 30)

theorem classificada_dobra : prazoDecisaoCorrecao true = 2 * prazoDecisaoCorrecao false := by decide

/-- A request of Monday, 2 March 2026: the grant exists on the 10th (the 17th in a classified
area), and a refusal of 1 June does not undo it. -/
theorem tacito_apos_prazo_em_dias_uteis :
    [9, 10].map (fun d => deferidoTacitamente ⟨2026, 3, 2⟩ ⟨2026, 3, d⟩ false none none) =
      [false, true]
    ∧ [16, 17].map (fun d => deferidoTacitamente ⟨2026, 3, 2⟩ ⟨2026, 3, d⟩ true none none) =
      [false, true]
    ∧ deferidoTacitamente ⟨2026, 3, 2⟩ ⟨2026, 6, 1⟩ false (some ⟨2026, 6, 1⟩) none = true := by
  decide +kernel

/-- The same request in a classified area, received by the ICN on 3 March: an unfavourable opinion
of the 10th, the fifth working day, bars the grant; one of the 11th comes too late, and a favourable
one does not bar it. -/
example : [(10, false), (11, false), (10, true)].map (fun (d, favoravel) =>
      deferidoTacitamente ⟨2026, 3, 2⟩ ⟨2026, 4, 1⟩ true none
        (some (⟨2026, 3, 3⟩, ⟨⟨2026, 3, d⟩, favoravel⟩))) = [false, true, true] := by
  decide +kernel

/-- An action ended on 1-5-2026: the 30th day is a Sunday, so 1 June is in time. -/
example : [1, 2].map (fun d => comunicacaoResultadoTempestiva ⟨2026, 5, 1⟩ ⟨2026, 6, d⟩) =
    [true, false] := by
  decide +kernel

/-! ## Art. 117 — classified areas -/

/-- Source: DL 202/2004 [decreto] art. 117 n.º 2 (vigor 2005-11-29). Authorizations of art. 4 in classified areas depend on a favourable opinion of the ICN. -/
def autorizacaoArt4Valida (areaClassificada parecerFavoravel autorizada : Bool) : Bool :=
  autorizada && (!areaClassificada || parecerFavoravel)

/-- Last day of the ICN's 15 working days on the PAE, `none` while a request keeps it suspended.
`pedido` holds the day the first request entered the DGRF and, if any, that of the reply at the ICN.
Source: DL 202/2004 [decreto] art. 117 n.º 3 e n.º 5 (vigor 2005-11-29). -/
def fimPrazoParecerPAE (recebidoNoICN hoje : Date)
    (pedido : Option (Date × Option Date)) : Option Date :=
  let semSuspensao := fimDiasUteis recebidoNoICN 15
  match pedido with
  | none => some semSuspensao
  | some (entrada, resposta) =>
    if semSuspensao < entrada then some semSuspensao
    else (resposta.filter fun r => decide (r ≤ hoje)).map fun r =>
      fimDiasUteis recebidoNoICN (15 + uteisEntre calendario.biz entrada.toDays r.toDays)

/-- The procedure on the PAE may go on without the opinion: the period ended and none was given
within it (`parecer` is its date).
Source: DL 202/2004 [decreto] art. 117 n.º 3 (vigor 2005-11-29). -/
def parecerPAEPodeDispensar (recebidoNoICN hoje : Date) (pedido : Option (Date × Option Date))
    (parecer : Option Date) : Bool :=
  (fimPrazoParecerPAE recebidoNoICN hoje pedido).any fun fim => emFalta fim hoje parecer

/-- The DGRF has five working days to forward the PAE to the ICN.
Source: DL 202/2004 [decreto] art. 117 n.º 4 (vigor 2005-11-29). -/
def remessaPAETempestiva (recebidoNaDGRF remetido : Date) : Bool :=
  decide (recebidoNaDGRF ≤ remetido) && decide (remetido ≤ fimDiasUteis recebidoNaDGRF 5)

/-- Source: DL 202/2004 [decreto] art. 117 n.º 7 (vigor 2005-11-29). In classified areas hunting is not allowed until the PAE is approved. -/
def cacaPermitidaAreaClassificada (areaClassificada paeAprovado : Bool) : Bool := !areaClassificada || paeAprovado

/-- Source: DL 202/2004 [decreto] art. 117 n.º 8 (vigor 2005-11-29). The PAE proposes species and methods, numbers to kill (with sex and age for major game other than wild boar), and number of hunting days and piece limit. -/
def paeCompleto (especiesEProcessos numeroExemplares jornadasELimite cacaMaiorNaoJavali sexoIdadeIndicados : Bool) : Bool :=
  especiesEProcessos && numeroExemplares && jornadasELimite && (!cacaMaiorNaoJavali || sexoIdadeIndicados)

/-- PAE received by the ICN on 2-3-2026. With no request the period ends on 23 March; with one
from the 4th to the 10th, on the 27th; while unanswered it does not end. -/
theorem suspensao_alonga_prazo :
    [23, 24].map (fun d => parecerPAEPodeDispensar ⟨2026, 3, 2⟩ ⟨2026, 3, d⟩ none none) =
      [false, true]
    ∧ [27, 28].map (fun d => parecerPAEPodeDispensar ⟨2026, 3, 2⟩ ⟨2026, 3, d⟩
        (some (⟨2026, 3, 4⟩, some ⟨2026, 3, 10⟩)) none) = [false, true]
    ∧ parecerPAEPodeDispensar ⟨2026, 3, 2⟩ ⟨2026, 4, 20⟩
        (some (⟨2026, 3, 4⟩, none)) none = false := by
  decide +kernel

/-- A request made on 1 April, after the period ended, does not reopen it. -/
example : parecerPAEPodeDispensar ⟨2026, 3, 2⟩ ⟨2026, 4, 20⟩
    (some (⟨2026, 4, 1⟩, some ⟨2026, 5, 29⟩)) none = true := by
  decide +kernel

/-- The PAE forwarded on the fifth working day, 9 March, is in time. -/
example : [9, 10].map (fun d => remessaPAETempestiva ⟨2026, 3, 2⟩ ⟨2026, 3, d⟩) =
    [true, false] := by
  decide +kernel

theorem sem_pae_sem_caca : cacaPermitidaAreaClassificada true false = false := by decide

/-! ## Arts. 120 and 121 — ICN opinions -/

/-- Source: DL 202/2004 [decreto] art. 120 n.º 2 (vigor 2005-11-29). Working days for the ICN
opinion on rabbit hunting in July and on ferret hunting. -/
def prazoParecerCoelhoFurao : Nat := 5

/-- Source: DL 202/2004 [decreto] art. 120 n.º 4 (vigor 2005-11-29). Working days for the ICN
opinion on the editais listed. -/
def prazoParecerEditais : Nat := 10

/-- After `prazo` working days with no opinion (`parecer` is its date) the procedure goes on
without it. Source: DL 202/2004 [decreto] art. 120 n.º 2 (vigor 2005-11-29). -/
def podeProsseguirSemParecer (pedido hoje : Date) (prazo : Nat) (parecer : Option Date) : Bool :=
  emFalta (fimDiasUteis pedido prazo) hoje parecer

/-- May be authorised: with a favourable opinion, or once the period ended with none given within
it. `fim` is the last day of the period, `none` while suspended.
Source: DL 202/2004 [decreto] art. 117 n.º 3, art. 120 n.ºs 2, 4, 5 e art. 121 n.º 1 (vigor
2005-11-29). -/
def podeAutorizarComParecer (fim : Option Date) (hoje : Date) (parecer : Option Parecer) : Bool :=
  parecer.any (fun p => p.favoravel && decide (p.data ≤ hoje))
    || fim.any fun f => emFalta f hoje (parecer.map Parecer.data)

/-- An unfavourable opinion given in time bars the authorization on any later day. -/
theorem parecer_desfavoravel_no_prazo_impede (fim hoje : Date) (p : Parecer)
    (hf : p.favoravel = false) (hp : p.data ≤ fim) :
    podeAutorizarComParecer (some fim) hoje (some p) = false := by
  simp [podeAutorizarComParecer, emFalta, hf, hp]

/-- Opinion on a correction asked on 2-3-2026: silence lets the DGRF decide only from the 10th,
and an unfavourable opinion of 1 April comes too late to bar it. -/
example : [9, 10].map (fun d => podeProsseguirSemParecer ⟨2026, 3, 2⟩ ⟨2026, 3, d⟩
      prazoParecerCorrecao none) = [false, true]
    ∧ podeAutorizarComParecer (some (fimDiasUteis ⟨2026, 3, 2⟩ prazoParecerCorrecao))
      ⟨2026, 4, 2⟩ (some ⟨⟨2026, 4, 1⟩, false⟩) = true := by
  decide +kernel

/-- Source: DL 202/2004 [decreto] art. 120 n.º 3 (vigor 2005-11-29). Hunting deer, fallow deer, roe deer and mouflon on unmanaged land needs the joint authorization of the two ministries. -/
def cacaVeadoEtcNaoOrdenadoPermitida (autorizacaoConjunta : Bool) : Bool := autorizacaoConjunta

/-- Source: DL 202/2004 [decreto] art. 120 n.º 6 (vigor 2005-11-29). Montarias and batidas to major game need prior notice to the ICN. -/
def montariaMaiorValida (comunicadaAoICN : Bool) : Bool := comunicadaAoICN

/-- Source: DL 202/2004 [decreto] art. 121 n.º 3 (vigor 2005-11-29). The ICN pays the indemnity of art. 115 n.º 1 when the refusal results from its unfavourable opinion. -/
def icnPagaIndemnizacao (indeferido indeferimentoResultaDeParecerDesfavoravel : Bool) : Bool :=
  indeferido && indeferimentoResultaDeParecerDesfavoravel

theorem parecer_correcao_dentro_da_decisao : prazoParecerCorrecao ≤ prazoDecisaoCorrecao false := by decide

theorem parecer_correcao_classificada : prazoParecerCorrecao < prazoDecisaoCorrecao true := by decide

theorem icn_nao_paga_se_deferido (b : Bool) : icnPagaIndemnizacao false b = false := by simp [icnPagaIndemnizacao]

/-! ## Art. 129 — seizure -/

/-- Source: DL 202/2004 [decreto] art. 129 n.º 1 (vigor 1900-01-01). Provisional seizure of objects used or meant for the infraction, or fit to serve as proof. -/
def podeApreender (serviuOuDestinava serviraDeProva : Bool) : Bool := serviuOuDestinava || serviraDeProva

/-- Source: DL 202/2004 [decreto] art. 129 n.º 2 e n.º 3 (vigor 1900-01-01). Return when the proof no longer needs it (unless it may be declared forfeit), or when the decision is final and the object was not declared forfeit. -/
def deveRestituir (necessarioParaProva podeSerPerdido decisaoDefinitiva declaradoPerdido : Bool) : Bool :=
  (!necessarioParaProva && !podeSerPerdido) || (decisaoDefinitiva && !declaradoPerdido)

/-- Forfeit to the State if not claimed within two months of the notification (`reclamacao` is the
date of the claim). Source: DL 202/2004 [decreto] art. 129 n.º 4 (vigor 1900-01-01). -/
def perdidoPorNaoReclamacao (notificacao hoje : Date) (reclamacao : Option Date) : Bool :=
  emFalta (passaFim (addMonths notificacao 2)) hoje reclamacao

/-- Source: DL 202/2004 [decreto] art. 129 n.º 5 (vigor 1900-01-01). Forfeited goods and products go to the DGRF (the beneficiary). -/
def beneficiarioDosBensPerdidos : String := "DGRF"

theorem perdido_dois_meses :
    perdidoPorNaoReclamacao ⟨2026, 1, 31⟩ ⟨2026, 3, 31⟩ none = false
    ∧ perdidoPorNaoReclamacao ⟨2026, 1, 31⟩ ⟨2026, 4, 1⟩ none = true := by
  decide +kernel

/-- A claim made in June does not save objects already forfeit; and where the two months end on a
Sunday, 31 May, they are forfeit only from 2 June. -/
example : perdidoPorNaoReclamacao ⟨2026, 1, 31⟩ ⟨2026, 6, 15⟩ (some ⟨2026, 6, 10⟩) = true
    ∧ [1, 2].map (fun d => perdidoPorNaoReclamacao ⟨2026, 3, 31⟩ ⟨2026, 6, d⟩ none) =
      [false, true] := by
  decide +kernel

theorem prova_necessaria_nao_restitui (p d : Bool) : deveRestituir true p false d = false := by
  simp [deveRestituir]

/-! ## Arts. 132 to 134 — procedure -/

/-- 60 days, plus the extension asked with well-founded reasons and granted; the last day passes to
a working day. Source: DL 202/2004 [decreto] art. 132 n.º 1 e n.º 2 (vigor 1900-01-01). -/
def fimInstrucao (inicio : Date) (prorrogacaoDias : Option Nat)
    (fundadasRazoes concedida : Bool) : Date :=
  let extra := if fundadasRazoes && concedida then prorrogacaoDias.getD 0 else 0
  passaFimNoRegisto (inicio.addDays (60 + extra))

/-- The accused answers within 15 days of the notification; the last day passes to a working day.
Source: DL 202/2004 [decreto] art. 133 n.º 1 (vigor 1900-01-01). -/
def defesaTempestiva (notificacao resposta : Date) : Bool :=
  decide (resposta ≤ passaFimNoRegisto (notificacao.addDays 15))

/-- Source: DL 202/2004 [decreto] art. 133 n.º 3 (vigor 1900-01-01). The accused may replace witnesses until the day set for the hearing, bringing them himself. -/
def substituicaoTestemunhaPermitida (hoje diaDaAudicao : Date) (apresentadaPeloArguido : Bool) : Bool :=
  decide (hoje ≤ diaDaAudicao) && apresentadaPeloArguido

/-- The reasoned proposal within 20 days after the investigation ends; the last day passes to a
working day. Source: DL 202/2004 [decreto] art. 134 n.º 1 (vigor 1900-01-01). -/
def propostaTempestiva (fimDaInstrucao proposta : Date) : Bool :=
  decide (fimDaInstrucao ≤ proposta)
    && decide (proposta ≤ passaFimNoRegisto (fimDaInstrucao.addDays 20))

/-- In each case the last day is Sunday, 31 May 2026, and Monday, 1 June, is in time. -/
example : fimInstrucao ⟨2026, 4, 1⟩ none false false = ⟨2026, 6, 1⟩
    ∧ [1, 2].map (fun d => defesaTempestiva ⟨2026, 5, 16⟩ ⟨2026, 6, d⟩) = [true, false]
    ∧ [1, 2].map (fun d => propostaTempestiva ⟨2026, 5, 11⟩ ⟨2026, 6, d⟩) = [true, false] := by
  decide +kernel

/-- An extension of 30 days that was not granted changes nothing. -/
example : fimInstrucao ⟨2026, 4, 1⟩ (some 30) true false = ⟨2026, 6, 1⟩
    ∧ fimInstrucao ⟨2026, 4, 1⟩ (some 30) true true = ⟨2026, 6, 30⟩ := by
  decide +kernel

/-! ## Art. 137 — contra-ordenações and coimas -/

/-- The letters of art. 137 n.º 1 (contra-ordenações), in the order of the statute. -/
inductive Alinea
  | a | b | c | d | e | f | g | h | i | j | l | m | n | o | p | q | r | s | t | u | v | x | z
  | aa | bb | cc | dd | ee | ff | gg | hh | ii | jj | ll | mm | nn | oo | pp | qq | rr | ss | tt
  deriving DecidableEq, Repr

/-- The frames of art. 137 n.º 2. -/
inductive Faixa
  | A | B | C | D | E | F
  deriving DecidableEq, Repr

section
open Alinea

/-- Source: DL 202/2004 [decreto] art. 137 n.º 1 (vigor 2018-04-12). All the letters of n.º 1. -/
def todas : List Alinea :=
  [a, b, c, d, e, f, g, h, i, j, l, m, n, o, p, q, r, s, t, u, v, x, z,
   aa, bb, cc, dd, ee, ff, gg, hh, ii, jj, ll, mm, nn, oo, pp, qq, rr, ss, tt]

/-- Source: DL 202/2004 [decreto] art. 137 n.º 2 (vigor 2018-04-12). Letters of n.º 1 listed in each bracket of n.º 2, as in the text. -/
def listas : List (Faixa × List Alinea) :=
  [ (.A, [e, j, p, q, r, s, t, x, z, cc, ii, nn, tt]),
    (.B, [h, m, v, oo, pp]),
    (.C, [hh]),
    (.D, [g, l, dd, ee, ff]),
    (.E, [d, n, u, aa, ll, mm, qq, rr]),
    (.F, [a, b, c, f, i, o, bb, gg, jj, ss]) ]

end

/-- How many brackets of n.º 2 list this letter. -/
def ocorrencias (x : Alinea) : Nat := (listas.filter (fun l => decide (x ∈ l.2))).length

/-- The bracket of a letter (the first that lists it; `A` if none, which `cada_alinea_uma_faixa` rules out). -/
def faixaDe (x : Alinea) : Faixa :=
  match listas.find? (fun l => decide (x ∈ l.2)) with
  | some l => l.1
  | none => .A

/-- Source: DL 202/2004 [decreto] art. 137 n.º 2 (vigor 2018-04-12). (min, max) of the coima in cents for each bracket (individuals). -/
def moldura : Faixa → Cents × Cents
  | .A => (5000, 50000)
  | .B => (10000, 100000)
  | .C => (10000, 370000)
  | .D => (25000, 185000)
  | .E => (30000, 250000)
  | .F => (50000, 370000)

/-- Source: DL 202/2004 [decreto] art. 137 n.º 3 (vigor 2018-04-12). Maximum for legal persons, 22 400 EUR, in cents, for brackets a) to e) of n.º 2. -/
def tetoPessoaColectiva : Cents := 2240000

/-- Source: DL 202/2004 [decreto] art. 137 n.º 2 e n.º 3 (vigor 2018-04-12). Frame (min, max) in cents for an infraction, for an individual or a legal person; the legal-person maximum replaces the bracket maximum in brackets A to E only. -/
def coima (x : Alinea) (pessoaColectiva : Bool) : Cents × Cents :=
  let (lo, hi) := moldura (faixaDe x)
  if pessoaColectiva && faixaDe x != .F then (lo, tetoPessoaColectiva) else (lo, hi)

/-- Every letter of n.º 1 appears in exactly one bracket of n.º 2. -/
theorem cada_alinea_uma_faixa : ∀ x ∈ todas, ocorrencias x = 1 := by decide

/-- Every bracket has min ≤ max. -/
theorem molduras_validas : ∀ f ∈ [Faixa.A, .B, .C, .D, .E, .F], (moldura f).1 ≤ (moldura f).2 := by decide

/-- The legal-person ceiling never lowers the maximum. -/
theorem teto_pc_nunca_reduz : ∀ x ∈ todas, (coima x false).2 ≤ (coima x true).2 := by decide

/-- Finding that depends on the reading: if bracket f) keeps its maximum for legal persons, the
offence of n.º 1 a) (hunting without a valid licence, bracket f)) has for them a lower maximum than
that of n.º 1 u) (bracket e)). No inversion if DL 433/82 art. 17 n.º 2 applies to bracket f). -/
theorem pc_inversao : (coima Alinea.a true).2 < (coima Alinea.u true).2
    ∧ (coima Alinea.u false).2 < (coima Alinea.a false).2 := by decide

theorem pc_teto_nao_cobre_f : ∀ x ∈ todas, faixaDe x = .F → (coima x true).2 = (coima x false).2 := by decide

/-- Source: DL 202/2004 [decreto] art. 137 n.º 1 r) (vigor 2018-04-12). Hunting during the exceptional renewal period of art. 71 n.º 3 is a contra-ordenação of letter r). -/
def infraccaoRenovacaoExcepcional (fim hoje : Date) : Option Alinea :=
  if faseRenovacao fim hoje = .excepcional then some Alinea.r else none

/-- Source: DL 202/2004 [decreto] art. 137 n.º 1 o) e u) (vigor 2018-04-12). Letters for art. 79 n.º 4 (empty cartridges) and art. 79 n.º 3 a) to d) (forbidden ammunition). -/
def alinea79n4 : Alinea := Alinea.o

/-- Source: DL 202/2004 [decreto] art. 137 n.º 1 u) (vigor 2018-04-12). Letter for art. 79 n.º 3 a) to d) and art. 80 n.º 1. -/
def alinea79n3 : Alinea := Alinea.u

theorem transporte_recolha_mais_grave :
    (coima alinea79n3 false).2 < (coima alinea79n4 false).2 := by decide

theorem renovacao_excepcional_coima :
    infraccaoRenovacaoExcepcional ⟨2026, 1, 1⟩ ⟨2027, 1, 1⟩ = some Alinea.r
    ∧ coima Alinea.r false = (5000, 50000) := by
  decide +kernel

/-! ## Art. 139 — split of the coimas -/

/-- Shares of a coima in cents: 10% detecting entity, 20% investigating entity, 10% the one that
applies it, and the State the rest. Source: DL 202/2004 [decreto] art. 139 (vigor 1900-01-01). -/
def distribuicao (c : Int) : Int × Int × Int × Int :=
  (c * 10 / 100, c * 20 / 100, c * 10 / 100,
    c - (c * 10 / 100 + c * 20 / 100 + c * 10 / 100))

theorem distribuicao_soma_exata (c : Int) :
    (distribuicao c).1 + (distribuicao c).2.1 + (distribuicao c).2.2.1
      + (distribuicao c).2.2.2 = c := by
  simp only [distribuicao]
  omega

/-! ## Art. 148 — revenue -/

/-- Source: DL 202/2004 [decreto] art. 148 n.º 2 (vigor 2018-04-12). The Fundo Florestal Permanente receives 10% of the yearly revenue from hunting licences, up to 500 000 EUR (cents). -/
def receitaFFP (receitaLicencas : Int) : Int := min (receitaLicencas * 10 / 100) 50000000

/-- Source: DL 202/2004 [decreto] art. 148 n.º 3 (vigor 2018-04-12). The OSC involved in collecting the fees may keep 30% of them. -/
def parteOSC (taxasCobradas : Int) : Int := taxasCobradas * 30 / 100

theorem ffp_teto (r : Int) : receitaFFP r ≤ 50000000 := by
  simp only [receitaFFP]; omega

theorem ffp_atinge_teto (r : Int) : receitaFFP r = 50000000 ↔ 500000000 ≤ r := by
  simp only [receitaFFP]; omega

theorem ffp_monotona (a b : Int) (h : a ≤ b) : receitaFFP a ≤ receitaFFP b := by
  simp only [receitaFFP]; omega

/-! ## Art. 157 — municipal hunting councils -/

/-- Source: DL 202/2004 [decreto] art. 157 n.º 2 (vigor 2011-01-10). Voting members besides the president: 3 hunters, 2 farmers, 1 ZCT, 1 environmental association, 1 parish representative. -/
def vogaisComVoto : Nat := 3 + 2 + 1 + 1 + 1

/-- Source: DL 202/2004 [decreto] art. 157 n.º 2 (vigor 2011-01-10). Non-voting members: one from the DGRF, and one from the ICN if the municipality includes classified areas. -/
def vogaisSemVoto (areaClassificada : Bool) : Nat := if areaClassificada then 2 else 1

/-- Source: DL 202/2004 [decreto] art. 157 n.º 1 e n.º 2 (vigor 2011-01-10). Total members including the president (the mayor). -/
def totalMembros (areaClassificada : Bool) : Nat := 1 + vogaisComVoto + vogaisSemVoto areaClassificada

/-- Source: DL 202/2004 [decreto] art. 157 n.º 4 (vigor 2011-01-10). The term is four years. -/
def fimMandato (inicio : Date) : Date := addMonths inicio 48

/-- With the president voting (the text does not say), the council has nine voting members, an odd number, so a vote cannot tie. -/
theorem votantes_impares : (1 + vogaisComVoto) % 2 = 1 := by decide

theorem membros_com_icn : totalMembros true = totalMembros false + 1 := by decide

end Law.Acts.DL_202_2004.P002
