import Law.Common
import Law.Coimas.Ambiente
import Law.Prazos.Counting

/-!
# DL 226-A/2007 (regime of water-resources use titles): arts. 46–91 (batch 014)

## Articles formalized (`DL 226-A/2007 [decreto]`, text from `data/dre.sqlite3`)
* art. 46 (deactivation of groundwater abstractions within 15 days of the end of exploitation);
* art. 47 n.ºs 1–4 (wave-energy occupation of the maritime public domain: three modalities by installed power);
* art. 49 n.º 2, art. 62 n.ºs 1–5, art. 70 n.ºs 1–2, art. 72 n.ºs 1–2 (conditions of the use and the 30-day
  insurance / caução duty after the title is issued);
* art. 66 n.ºs 1, 4 (technical responsible: qualification; 30-day communication of a change);
* art. 67 n.ºs 2, 3, 5 (final inspection within 30 days, opinion within 20 days, energy follow-up);
* art. 80 n.ºs 1–2, 4 (costs of inspection borne by the infractor; 15 days to pay; reference laboratory);
* art. 81 n.ºs 1–4, 6 (classification of the environmental offences; frames, halved for an attempt;
  publicity of the condemnation);
* art. 84 (works done at the infractor's expense; 20 days to pay before the documents become executive title);
* art. 85 (sanção pecuniária compulsória: daily amounts, one-month cap);
* art. 89 (unlicensed uses existing on entry into force: 2-year application, alterations, fee, coima exemption);
* art. 90 n.ºs 1, 2, 4, 6 (transitional rules on titles; concession term after conversion; 1-year studies);
* art. 91 n.ºs 1, 2, 5, 6 (regularisation of hydro power plants: 2-year deadlines; equilibrium payment).

## Modelling choices and readings
* Entry into force: art. 98 "entra em vigor no dia 1 de Junho de 2007" (read from the DB, defined locally).
* The decree has no rule of its own on counting. The periods in days of a procedure (arts. 67 n.ºs
  2–3, 80 n.º 2, 84 n.º 2) follow the CPA, art. 87: working days, and an end on a day when the
  service is closed moves to the next working day (`Law.Prazos.cpaEnd`).
* The other periods in days (arts. 46, 49 n.º 2, 62 n.º 5, 66 n.º 4, 70 n.º 2, 72 n.º 2) come after
  the cessation, the title or a change, with no procedure open. They follow the Código Civil, arts.
  279 and 296 (`Law.Prazos.ccEnd`): running days, 15 days are two weeks (d)), and an end on a Sunday
  or holiday moves (e)). The other reading counts them as periods of a procedure, in working days.
* Periods in years end on the corresponding day (`Law.Prazos.addMonths`, CC art. 279 c)), and an end
  on a Sunday or holiday moves: that of art. 90 n.º 6 ends on Monday, 2 June 2008. Those of arts. 89
  n.º 1 and 91 end on 1 June 2009, a Monday.
* The DB has no act that extends the two years of art. 89 n.º 1: the consolidated text and the
  republication (DL 11/2023, anexo XI) both say «no prazo de dois anos».
* Judgment facts ("afectem", "se justifique", "especialidade adequada") are `Bool` inputs.
* Art. 47: power in kW. The modality is chosen by purpose; the article only bounds the power of each.
* Art. 81: an offence is identified by number (1–3) and letter; revoked letters (2 l), 3 e)) classify nothing.
  The coima frames are those of Lei 50/2006 (`Law.Coimas.Ambiente.t15`). In n.º 6 "montante máximo da coima
  abstracta aplicável" is read as the maximum of the art. 22 frame, halved for an attempt but
  unmodified by arts. 23 / 26 Lei 50/2006.
* Art. 81 n.º 4 punishes the attempt in every class. For the graves and muito graves both limits are
  halved by Lei 50/2006 art. 10. That article does not cover the leves; this module halves them too,
  because an attempt is punished «especialmente atenuada» (DL 433/1982 art. 13 n.º 2, which applies
  through Lei 50/2006 art. 2 n.º 1) and Lei 50/2006 art. 23-B says that a special attenuation halves
  both limits. The other reading: art. 10 leaves out the attempt of a leve, and there is
  none to punish.
* Art. 85: "um mês a contar da data fixada na decisão" is the window [date, addMonths date 1).
  Amounts in cents.

## Findings
None.

## Notes (not findings)
* Art. 89 n.º 6 (`exemption89_unbounded`, `exemption89_after_deadline`): the users who applied in
  time «ficam isentos de aplicação de coima pela utilização não titulada até à emissão do respectivo
  título» (same text in the republication in DL 11/2023, anexo XI). Under n.º 3 the alterations
  imposed «são efectuadas no prazo fixado pela autoridade competente, […] só sendo o título emitido
  após a sua realização». Art. 81 n.º 2 j) punishes «O incumprimento dos prazos referidos nos n.os 1
  e 3 do artigo 89.º», but does not end the exemption. There are two readings, and only the first
  leaves a gap:
  - the exemption ends only with the title: a user who never makes the alterations never gets one,
    and stays exempt from the muito grave coima of art. 81 n.º 3 a) at every date, exposed only to
    the grave offence of n.º 2 j);
  - the exemption presupposes a live procedure and protects only whoever meets the period of n.º 3:
    it ends when that period is missed.
* Art. 85 n.º 1 attaches the daily sanction to "cada dia de atraso no pagamento da coima" while its cases
  a)–b) are non-compliance with orders and with information duties; the daily amounts are formalized as written.
* Art. 85 n.º 2: 250 € is both the maximum for natural persons and the minimum for legal persons (contiguous, no gap).
* Art. 47: up to 5 MW both the I&D and the pre-commercial modality are open (`wave_5MW_both`); this is a choice
  by purpose, not a conflict.
* Arts. 89 n.º 1, 90 n.º 6, 91 n.ºs 1, 2, 5 are spent transitional deadlines (2008-06-02 /
  2009-06-01), formalized because the art. 89 n.º 6 exemption and art. 81 n.º 2 j) still depend on
  them.

## Left out
* Art. 91 n.º 3: final dates of the concessions are in Anexo III, which the DB has only as "(ver documento
  original)"; the start date (entry into force of DL 183/95) is a parameter.
* Art. 46 sealing procedure, art. 49 n.º 1, art. 66 n.ºs 2–3, art. 67 n.ºs 1, 4, art. 70 n.º 3, art. 80 n.ºs 3, 5,
  art. 81 n.º 5 (graduation criteria of Lei 58/2005 art. 97), art. 90 n.ºs 3, 5: responsibility / procedure,
  nothing decidable. The amounts of the caução (Anexo I) are not in this batch.
-/

namespace Law.Acts.DL_226_A_2007.P014

open Law
open Law.Coimas.Ambiente (Grav Who Cul t15)
open Law.Prazos (Cal addC_mono_s addMonths ccEnd ccOpen cpaEnd pt roll roll_mono)

/-! ## Common: entry into force and day periods -/

/-- Source: DL 226-A/2007 [decreto] art. 98 (vigor 1900-01-01). "entra em vigor no dia 1 de Junho de 2007". -/
def entradaEmVigor : Date := ⟨2007, 6, 1⟩

/-- An act is within a period of `n` days of a procedure.

Source: DL 4/2015 [anexo] art. 87 b), c), f) (vigor 1900-01-01). -/
def emPrazoUtil (C : Cal) (start act : Date) (n : Nat) : Bool :=
  decide (act.toDays ≤ cpaEnd C false start.toDays n)

/-- An act is within a period of `n` days that does not belong to a procedure.

Source: DL 47344/1966 [anexo] art. 279 b), d), e) and art. 296 (vigor 1900-01-01). -/
def emPrazoCivil (C : Cal) (start act : Date) (n : Nat) : Bool :=
  decide (act.toDays ≤ ccEnd C start.toDays n)

/-! ## Art. 46 — deactivation of abstractions -/

/-- Source: DL 226-A/2007 [decreto] art. 46 (vigor 1900-01-01). An abstraction that lost its function must be
deactivated within 15 days after exploitation ceased (sealing per the authority, not modelled). -/
def prazoDesativacao : Nat := 15

/-- Breach of art. 46: function lost and not deactivated in time (`desativada = none`: never
deactivated).

Source: DL 226-A/2007 [decreto] art. 46 (vigor 1900-01-01), "no prazo de 15 dias após a cessação da
exploração"; DL 47344/1966 [anexo] art. 279 b), d), e) (vigor 1900-01-01). -/
def breach46 (C : Cal) (perdeuFuncao : Bool) (cessacao : Date) (desativada : Option Date) : Bool :=
  perdeuFuncao && match desativada with
    | none => true
    | some d => !emPrazoCivil C cessacao d prazoDesativacao

/-! ## Art. 47 — wave energy -/

inductive ModOndas | investigacao | preComercial | comercial deriving DecidableEq, Repr

/-- Source: DL 226-A/2007 [decreto] art. 47 n.ºs 2–4 (vigor 1900-01-01). Power ceiling/floor per modality, kW:
I&D "até 5 MW", pre-commercial "até 25 MW", commercial "superior a 25 MW". -/
def ondasAdmissivel : ModOndas → Nat → Bool
  | .investigacao, p => p ≤ 5000
  | .preComercial, p => p ≤ 25000
  | .comercial, p => 25000 < p

/-- Every installed power has some modality; commercial is exactly the complement of pre-commercial. -/
theorem wave_cover (p : Nat) :
    (ondasAdmissivel .preComercial p || ondasAdmissivel .comercial p) = true ∧
    (ondasAdmissivel .preComercial p && ondasAdmissivel .comercial p) = false := by
  simp only [ondasAdmissivel]; by_cases h : p ≤ 25000 <;> simp [h] <;> omega

/-- The I&D range is contained in the pre-commercial one (choice by purpose). -/
theorem wave_5MW_both (p : Nat) (h : ondasAdmissivel .investigacao p = true) :
    ondasAdmissivel .preComercial p = true := by
  simp only [ondasAdmissivel, decide_eq_true_eq] at *; omega

/-! ## Arts. 49, 62, 70, 72 — insurance / caução within 30 days of the title -/

/-- Source: DL 226-A/2007 [decreto] art. 49 n.º 2 (vigor 1900-01-01); art. 62 n.º 5 (vigor 1900-01-01);
art. 70 n.º 2 (vigor 1900-01-01); art. 72 n.º 2 (vigor 1900-01-01). Insurance policy or caução within 30 days
of the issuance of the licence / title. -/
def prazoSeguro : Nat := 30

/-- The holder of a wastewater rejection licence complies iff the insurance or caução is in place in
time. The same rule holds for arts. 62 n.º 5, 70 n.º 2 and 72 n.º 2.

Source: DL 226-A/2007 [decreto] art. 49 n.º 2 (vigor 1900-01-01), "no prazo de 30 dias a contar da
emissão da licença"; DL 47344/1966 [anexo] art. 279 b), e) (vigor 1900-01-01). -/
def seguroEmPrazo (C : Cal) (emissao : Date) (apresentado : Option Date) : Bool :=
  match apresentado with
  | none => false
  | some d => emPrazoCivil C emissao d prazoSeguro

/-- Title of 1 May 2026: day 30 is Sunday, 31 May, and the last day is 1 June. -/
example : seguroEmPrazo pt ⟨2026, 5, 1⟩ (some ⟨2026, 6, 1⟩) = true ∧
    seguroEmPrazo pt ⟨2026, 5, 1⟩ (some ⟨2026, 6, 2⟩) = false := by decide +kernel

/-- Kind of work, for art. 62 n.ºs 1–2. -/
inductive Obra | edificacao | muro | vedacao | alteracao | demolicao | outra
  | infraHidraulica | aterro | escavacao deriving DecidableEq, Repr

/-- Source: DL 226-A/2007 [decreto] art. 62 n.ºs 1–2 (vigor 1900-01-01). "construção" is every work except
hydraulic infrastructures, landfills or excavations. -/
def isConstrucao : Obra → Bool
  | .infraHidraulica | .aterro | .escavacao => false
  | _ => true

/-- The twelve interests of art. 62 n.º 3 a)–m): `true` = affected by the construction. -/
structure Afeta62 where
  a_corrente : Bool
  b_ecossistemas : Bool
  c_integridade : Bool
  d_subterraneas : Bool
  e_agricolas : Bool
  f_captacao : Bool
  g_planos : Bool
  h_obrasMarginais : Bool
  i_floraFauna : Bool
  j_costeiros : Bool
  l_ripicola : Bool
  m_acesso : Bool

/-- Source: DL 226-A/2007 [decreto] art. 62 n.ºs 3–4 (vigor 1900-01-01). A construction is permitted only if it
affects none of a)–m); the title presupposes the designers' termo de responsabilidade. -/
def construcaoPermitida (x : Afeta62) (termoResponsabilidade : Bool) : Bool :=
  termoResponsabilidade &&
  !(x.a_corrente || x.b_ecossistemas || x.c_integridade || x.d_subterraneas || x.e_agricolas ||
    x.f_captacao || x.g_planos || x.h_obrasMarginais || x.i_floraFauna || x.j_costeiros ||
    x.l_ripicola || x.m_acesso)

/-- Source: DL 226-A/2007 [decreto] art. 70 n.º 1 (vigor 1900-01-01). Moored/anchored vessels without own propulsion
are permitted only if they affect none of a)–e) (main uses, other uses, water body, beds/banks/ecosystems,
licensed infrastructures). -/
def embarcacaoPermitida (a b c d e : Bool) : Bool := !(a || b || c || d || e)

/-- Source: DL 226-A/2007 [decreto] art. 72 n.º 1 (vigor 1900-01-01). Floating timber transport / fixed floating
structures are permitted only if they affect none of a)–e). -/
def flutuantePermitido (a b c d e : Bool) : Bool := !(a || b || c || d || e)

/-! ## Arts. 66–67 — hydraulic infrastructures -/

/-- Source: DL 226-A/2007 [decreto] art. 66 n.º 1 (vigor 1900-01-01). Technical responsible: degree in an
adequate speciality and technical fitness recognised by the professional order. -/
def responsavelHabilitado (licenciaturaAdequada idoneidadeReconhecida : Bool) : Bool :=
  licenciaturaAdequada && idoneidadeReconhecida

/-- The promoter communicates in time a change of the technical responsible, with the proposal of
the new one and the respective termo de responsabilidade.

Source: DL 226-A/2007 [decreto] art. 66 n.º 4 (vigor 1900-01-01), "no prazo de 30 dias"; DL
47344/1966 [anexo] art. 279 b), e) (vigor 1900-01-01). -/
def mudancaComunicada (C : Cal) (mudanca : Date) (comunicacao : Option Date)
    (proposta termo : Bool) : Bool :=
  proposta && termo && match comunicacao with
    | none => false
    | some d => emPrazoCivil C mudanca d 30

/-- Final inspection in time after the applicant's notice of completion, and opinion in time after
the inspection.

Source: DL 226-A/2007 [decreto] art. 67 n.ºs 2–3 (vigor 1900-01-01), "no prazo máximo de 30 dias",
"no prazo de 20 dias"; DL 4/2015 [anexo] art. 87 c), f) (vigor 1900-01-01). -/
def autoridadeEmPrazo (C : Cal) (notificacao vistoria parecer : Date) : Bool :=
  emPrazoUtil C notificacao vistoria 30 && emPrazoUtil C vistoria parecer 20

/-- The latest opinion in time is the one that uses up both periods. -/
theorem parecer_le_prazos_cheios (C : Cal) (n v p : Date)
    (h : autoridadeEmPrazo C n v p = true) :
    p.toDays ≤ cpaEnd C false (cpaEnd C false n.toDays 30) 20 := by
  simp only [autoridadeEmPrazo, emPrazoUtil, Bool.and_eq_true, decide_eq_true_eq] at h
  refine Nat.le_trans h.2 ?_
  simp only [cpaEnd, Bool.false_eq_true, ↓reduceIte] at h ⊢
  exact roll_mono _ (addC_mono_s _ h.1 20)

/-- Completion notified on 2 March 2009: inspection until 14 April and opinion until 13 May, 72 days
after the notice. -/
example :
    let vistoria := cpaEnd pt false (Date.toDays ⟨2009, 3, 2⟩) 30
    Date.ofDays vistoria = ⟨2009, 4, 14⟩ ∧
    Date.ofDays (cpaEnd pt false vistoria 20) = ⟨2009, 5, 13⟩ ∧
    cpaEnd pt false vistoria 20 = Date.toDays ⟨2009, 3, 2⟩ + 72 := by
  decide +kernel

/-- Source: DL 226-A/2007 [decreto] art. 67 n.º 5 (vigor 1900-01-01). For energy infrastructures a favourable
opinion must be communicated immediately to the DRE / DGEG. -/
def comunicarDGEG (energia parecerFavoravel : Bool) : Bool := energia && parecerFavoravel

/-! ## Arts. 80, 84 — costs borne by the infractor -/

/-- Source: DL 226-A/2007 [decreto] art. 80 n.º 1 (vigor 1900-01-01). Inspection costs are borne by the infractor
whenever there is no title or the conditions of the title were breached. -/
def encargosInfrator (semTitulo incumprimentoCondicoes : Bool) : Bool := semTitulo || incumprimentoCondicoes

/-- The infractor pays the inspection costs in time.

Source: DL 226-A/2007 [decreto] art. 80 n.º 2 (vigor 1900-01-01), "no prazo máximo de 15 dias"; DL
4/2015 [anexo] art. 87 c), f) (vigor 1900-01-01). -/
def pagamento80EmPrazo (C : Cal) (notificacao pagamento : Date) : Bool :=
  emPrazoUtil C notificacao pagamento 15

/-- Source: DL 226-A/2007 [decreto] art. 80 n.º 4 (vigor 1900-01-01). On divergence of results on the same sample
between the inspecting laboratory and the holder, the Laboratório de Referência do Ambiente analyses it. -/
def analiseLRA (mesmaAmostra resultadosDivergem : Bool) : Bool := mesmaAmostra && resultadosDivergem

/-- After non-compliance with a reposition order the authority may do the works at the infractor's
cost; the expense documents become executive title if not paid voluntarily in time (`pago = none`:
not paid).

Source: DL 226-A/2007 [decreto] art. 84 n.ºs 1–2 (vigor 1900-01-01), "no prazo de 20 dias a contar
da sua notificação"; DL 4/2015 [anexo] art. 87 c), f) (vigor 1900-01-01). -/
def tituloExecutivo84 (C : Cal) (notificacao hoje : Date) (pago : Option Date) : Bool :=
  !emPrazoUtil C notificacao hoje 20 && match pago with
    | none => true
    | some d => !emPrazoUtil C notificacao d 20

/-! ## Art. 81 — classification of offences -/

/-- Source: DL 226-A/2007 [decreto] art. 81 n.ºs 1–3 (vigor 2009-05-30). Class of the offence in number `n` and
letter `l`; revoked letters (n.º 2 l), n.º 3 e)) and non-existent ones give `none`. -/
def classe81 (n : Nat) (l : String) : Option Grav :=
  if n = 1 ∧ l ∈ ["a", "b", "c", "d", "e"] then some .leve
  else if n = 2 ∧ l ∈ ["a", "b", "c", "d", "e", "f", "g", "h", "i", "j"] then some .grave
  else if n = 3 ∧ l ∈ ["a", "b", "c", "d", "f", "g", "h", "i", "j", "l", "m", "n", "o", "p", "q",
      "r", "s", "t", "u"] then some .mg
  else none

/-- Frame of the class, with both limits halved for an attempt. For a leve that is a reading (see
the header). An attempt presupposes dolo (DL 433/1982 art. 12 n.º 1, «que decidiu cometer»), so with
`Cul.neg` the halved frame has no use, and `coimaFrame81` does not give it.

Source: Lei 50/2006 [corpo] art. 10 (vigor 1900-01-01), "sendo os limites mínimos e máximos da
respectiva coima reduzidos a metade"; DL 433/1982 [corpo] art. 13 n.º 2 (vigor
1995-10-01); Lei 50/2006 [corpo] art. 23-B (vigor 2015-10-27). -/
def moldura81 (g : Grav) (w : Who) (c : Cul) (tentativa : Bool) : Law.Coimas.Ambiente.Frame :=
  let f := t15 g w c
  if tentativa then ⟨f.lo / 2, f.hi / 2⟩ else f

/-- The halving is exact in cents. -/
theorem moldura81_tentativa_metade (g : Grav) (w : Who) (c : Cul) :
    2 * (moldura81 g w c true).lo = (moldura81 g w c false).lo ∧
    2 * (moldura81 g w c true).hi = (moldura81 g w c false).hi := by
  cases g <;> cases w <;> cases c <;> decide

/-- Source: DL 226-A/2007 [decreto] art. 81 n.º 4 (vigor 2009-05-30), "A tentativa e a negligência
são puníveis". Frame of the offence in number `n` and letter `l`; there is none for an attempt by
negligence, which does not exist (DL 433/1982 art. 12 n.º 1). -/
def coimaFrame81 (n : Nat) (l : String) (w : Who) (c : Cul) (tentativa : Bool) :
    Option Law.Coimas.Ambiente.Frame :=
  if tentativa ∧ c = .neg then none
  else (classe81 n l).map (fun g => moldura81 g w c tentativa)

/-- Use without a title attempted by a natural person: 10 000 to 100 000 €, half of the 20 000 to
200 000 € of the consummated offence. -/
example : coimaFrame81 3 "a" .sing .dolo true = some ⟨1000000, 10000000⟩ ∧
    coimaFrame81 3 "a" .sing .dolo false = some ⟨2000000, 20000000⟩ ∧
    coimaFrame81 3 "a" .sing .neg true = none := by decide

/-- Publicity may be ordered for every muito grave condemnation, and for a grave one whose concrete
coima exceeds half of the maximum of the abstract frame.

Source: DL 226-A/2007 [decreto] art. 81 n.º 6 (vigor 2009-05-30). -/
def publicidade81 (g : Grav) (w : Who) (c : Cul) (tentativa : Bool) (coima : Nat) : Bool :=
  match g with
  | .mg => true
  | .grave => decide ((moldura81 .grave w c tentativa).hi < 2 * coima)
  | .leve => false

/-- Breach of art. 46 is the grave offence of n.º 2 h). -/
theorem art46_is_grave : classe81 2 "h" = some .grave := by decide

/-- For every grave frame the publicity threshold lies strictly inside the frame: the minimum grave coima is never
published, the maximum always may be. -/
theorem publicity_threshold_inside (w : Who) (c : Cul) (t : Bool) :
    publicidade81 .grave w c t (moldura81 .grave w c t).lo = false ∧
    publicidade81 .grave w c t (moldura81 .grave w c t).hi = true := by
  cases w <;> cases c <;> cases t <;> decide

/-! ## Art. 85 — sanção pecuniária compulsória -/

/-- Source: DL 226-A/2007 [decreto] art. 85 n.º 2 (vigor 1900-01-01). Daily amount bounds, cents:
"entre (euro) 50 e (euro) 250" (natural person), "entre (euro) 250 e (euro) 1000" (legal person). -/
def spcBounds : Who → Nat × Nat
  | .sing => (5000, 25000)
  | .col => (25000, 100000)

/-- Source: DL 226-A/2007 [decreto] art. 85 n.º 1 (vigor 1900-01-01). Applicable (if justified) only in cases a)
non-compliance with an order of measures, b) missing/false/inexact/incomplete information; one amount per day,
for days in the month counted from the date fixed in the decision. -/
def spcValid (justifica casoA casoB : Bool) (w : Who) (diario : Nat) (fixada : Date) (dias : Nat) : Bool :=
  justifica && (casoA || casoB) &&
  decide ((spcBounds w).1 ≤ diario ∧ diario ≤ (spcBounds w).2) &&
  decide (fixada.toDays + dias ≤ (addMonths fixada 1).toDays)

/-- Total of a valid sanction. -/
def spcTotal (diario dias : Nat) : Nat := diario * dias

/-- One month after any date with month 1–12 and day 1–31 is at most 31 days later. -/
theorem addMonths_one_le (t : Date) (hm : 1 ≤ t.m ∧ t.m ≤ 12) (hd : 1 ≤ t.d ∧ t.d ≤ 31) :
    (addMonths t 1).toDays ≤ t.toDays + 31 := by
  obtain ⟨y, m, d⟩ := t
  simp only at hm hd
  have : m = 1 ∨ m = 2 ∨ m = 3 ∨ m = 4 ∨ m = 5 ∨ m = 6 ∨ m = 7 ∨ m = 8 ∨ m = 9 ∨ m = 10 ∨ m = 11 ∨ m = 12 := by
    omega
  rcases this with h|h|h|h|h|h|h|h|h|h|h|h <;> subst h <;>
    simp only [addMonths, Date.toDays, Date.daysInMonth] <;>
    (try split) <;> simp <;> omega

/-- Ceiling of the whole sanction: 7 750 € for a natural person, 31 000 € for a legal person. -/
theorem spc_total_max (j a b : Bool) (w : Who) (diario dias : Nat) (t : Date)
    (hm : 1 ≤ t.m ∧ t.m ≤ 12) (hd : 1 ≤ t.d ∧ t.d ≤ 31) (h : spcValid j a b w diario t dias = true) :
    spcTotal diario dias ≤ (spcBounds w).2 * 31 := by
  have hb := addMonths_one_le t hm hd
  simp only [spcValid, Bool.and_eq_true, decide_eq_true_eq] at h
  obtain ⟨⟨_, ⟨_, h2⟩⟩, h3⟩ := h
  have hd' : dias ≤ 31 := by omega
  exact Nat.mul_le_mul h2 hd'

/-! ## Art. 89 — existing unlicensed uses -/

/-- Source: DL 226-A/2007 [decreto] art. 89 n.º 1 (vigor 1900-01-01). Application (identification, type,
location) "no prazo de dois anos" from entry into force: ends on 2009-06-01. -/
def prazo89 : Date := addMonths entradaEmVigor 24

theorem prazo89_val : prazo89 = ⟨2009, 6, 1⟩ := by decide

/-- State of a pre-existing unlicensed user under art. 89 (day numbers). -/
structure User89 where
  requerimento : Option Date      -- date of the n.º 1 application
  completo : Bool                 -- contains a)–c)
  alteracoesImpostas : Bool       -- n.º 2
  prazoAlteracoes : Date          -- n.º 3, fixed by the authority
  alteracoesFeitas : Option Date  -- n.º 3
  tituloEmitido : Option Date

/-- Source: DL 226-A/2007 [decreto] art. 89 n.ºs 1, 6 (vigor 1900-01-01). The application is in time. -/
def emPrazo89 (u : User89) : Bool :=
  u.completo && match u.requerimento with
    | none => false
    | some d => decide (d ≤ prazo89)

/-- Source: DL 226-A/2007 [decreto] art. 89 n.ºs 3–4 (vigor 1900-01-01). The title may be issued only after the
imposed alterations are done (or immediately if none were imposed). -/
def tituloCoerente (u : User89) : Prop :=
  ∀ t, u.tituloEmitido = some t → u.alteracoesImpostas = true →
    ∃ a, u.alteracoesFeitas = some a ∧ a ≤ t

/-- Source: DL 226-A/2007 [decreto] art. 89 n.º 6 (vigor 1900-01-01). Exemption from coima for the unlicensed use
on date `hoje`: applied in time, title not yet issued. -/
def isento89 (u : User89) (hoje : Date) : Bool :=
  emPrazo89 u && match u.tituloEmitido with
    | none => true
    | some t => decide (hoje < t)

/-- The water-resources fee is due on every day of the 2-year period, whatever the issuance of the
title.

Source: DL 226-A/2007 [decreto] art. 89 n.º 5 (vigor 1900-01-01), "durante o prazo referido no n.º
1". -/
def taxaDevida89 (hoje : Date) (_tituloEmitido : Bool) : Bool :=
  decide (entradaEmVigor ≤ hoje ∧ hoje ≤ prazo89)

/-- Source: DL 226-A/2007 [decreto] art. 81 n.º 2 j) (vigor 2009-05-30), with art. 89 n.ºs 1, 3. Breach of the
deadlines of art. 89 n.ºs 1 / 3 on date `hoje`. -/
def breach89 (u : User89) (hoje : Date) : Bool :=
  (decide (prazo89 < hoje) && !emPrazo89 u) ||
  (u.alteracoesImpostas && decide (u.prazoAlteracoes < hoje) &&
    match u.alteracoesFeitas with
    | none => true
    | some a => decide (u.prazoAlteracoes < a))

/-- One of the two readings of art. 89 n.º 6 (see the header): if the exemption ends only with the
title, a user who applied in time, had alterations imposed and never makes them is never issued a
coherent title, and so is exempt from the coima for unlicensed use at every date. -/
theorem exemption89_unbounded (u : User89) (hc : tituloCoerente u) (hp : emPrazo89 u = true)
    (hi : u.alteracoesImpostas = true) (hn : u.alteracoesFeitas = none) (hoje : Date) :
    isento89 u hoje = true := by
  unfold isento89
  cases ht : u.tituloEmitido with
  | none => simp [hp]
  | some t =>
    obtain ⟨a, ha, _⟩ := hc t ht hi
    rw [hn] at ha; cases ha

/-- On the same reading, after the n.º 3 deadline the same user commits the grave offence of art. 81
n.º 2 j), while the muito grave offence of art. 81 n.º 3 a) (use without title) cannot be punished
with a coima. -/
theorem exemption89_after_deadline (u : User89) (hc : tituloCoerente u) (hp : emPrazo89 u = true)
    (hi : u.alteracoesImpostas = true) (hn : u.alteracoesFeitas = none) (hoje : Date)
    (hl : u.prazoAlteracoes < hoje) :
    breach89 u hoje = true ∧ classe81 2 "j" = some .grave ∧ classe81 3 "a" = some .mg ∧
    isento89 u hoje = true := by
  refine ⟨?_, by decide, by decide, exemption89_unbounded u hc hp hi hn hoje⟩
  simp [breach89, hi, hn, decide_eq_true hl]

/-! ## Art. 90 — transitional rules on titles -/

/-- A procedure, in relation to the entry into force of the decree. -/
inductive Processo90 | findoAntes | pendente | posterior deriving DecidableEq, Repr

/-- The decree applies to the procedures pending on its entry into force and to the later ones. A
title issued under the previous law (`tituloAnterior`) stays in force as issued.

Source: DL 226-A/2007 [decreto] art. 90 n.ºs 1–2 (vigor 2009-09-23), "aplica-se aos processos
pendentes à data da sua entrada em vigor". -/
def aplicaRegimeNovo (processo : Processo90) (tituloAnterior : Bool) : Bool :=
  processo != .findoAntes && !tituloAnterior

/-- A licence requested in 2010 is under the decree, like a request pending in 2007. -/
example : aplicaRegimeNovo .posterior false = true ∧ aplicaRegimeNovo .pendente false = true := by
  decide

/-- Source: DL 226-A/2007 [decreto] art. 90 n.º 4 (vigor 2009-09-23). A licence that must become a concession stays
as issued unless the holder requests conversion; the concession term may not exceed what is needed to finish
amortising the investments made under the initial title (years). -/
def conversaoValida (requerida : Bool) (prazoConcessao anosAmortizacaoRestantes : Nat) : Bool :=
  requerida && decide (prazoConcessao ≤ anosAmortizacaoRestantes)

/-- Last day for the protection-perimeter studies of existing abstractions.

Source: DL 226-A/2007 [decreto] art. 90 n.º 6 (vigor 2009-09-23), "o prazo de um ano, contado da
data de entrada em vigor"; DL 47344/1966 [anexo] art. 279 c), e) (vigor 1900-01-01). -/
def prazoEstudos90 : Date := Date.ofDays (roll (ccOpen pt) (addMonths entradaEmVigor 12).toDays)

/-- 1 June 2008 is a Sunday. -/
theorem prazoEstudos90_val : prazoEstudos90 = ⟨2008, 6, 2⟩ := by decide +kernel

def estudos90EmPrazo (entrega : Date) : Bool := decide (entrega ≤ prazoEstudos90)

/-! ## Art. 91 — hydro power plants -/

/-- Source: DL 226-A/2007 [decreto] art. 91 n.ºs 1, 2, 5 (vigor 1900-01-01). Concession contracts (and the art. 89
n.º 1 elements) within at most two years of entry into force. -/
def prazo91 : Date := addMonths entradaEmVigor 24

/-- From the entry into force of the decree, the entities may use the water resources until the end
of the period, and after it only with the concession signed.

Source: DL 226-A/2007 [decreto] art. 91 n.º 2 (vigor 1900-01-01). -/
def habilitado91 (hoje : Date) (contratoOutorgado : Bool) : Bool :=
  decide (entradaEmVigor ≤ hoje) && (contratoOutorgado || decide (hoje ≤ prazo91))

/-- The use counts from the entry into force of DL 183/95 (parameter `inicio183`; the final dates
are in Anexo III, absent from the DB).

Source: DL 226-A/2007 [decreto] art. 91 n.º 3 (vigor 1900-01-01). -/
def inicioUtilizacao91Correto (inicio183 inicioContrato : Date) : Bool :=
  decide (inicioContrato = inicio183)

/-- A transfer of the rights to the plant companies requires the payment of the economic-financial
equilibrium value; without a transfer nothing is due.

Source: DL 226-A/2007 [decreto] art. 91 n.º 6 (vigor 1900-01-01). -/
def valorEquilibrio91Cumprido (transmissao valorPago : Bool) : Bool := !transmissao || valorPago

/-- Art. 91 n.º 2 and art. 89 n.º 1 set the same deadline for the art. 89 elements. -/
theorem prazo91_eq_prazo89 : prazo91 = prazo89 := rfl

end Law.Acts.DL_226_A_2007.P014
