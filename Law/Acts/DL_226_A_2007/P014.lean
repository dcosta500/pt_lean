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
* art. 81 n.ºs 1–4, 6 (classification of the environmental offences; publicity of the condemnation);
* art. 84 (works done at the infractor's expense; 20 days to pay before the documents become executive title);
* art. 85 (sanção pecuniária compulsória: daily amounts, one-month cap);
* art. 89 (unlicensed uses existing on entry into force: 2-year application, alterations, fee, coima exemption);
* art. 90 n.ºs 1, 2, 4, 6 (transitional rules on titles; concession term after conversion; 1-year studies);
* art. 91 n.ºs 1, 2, 5, 6 (regularisation of hydro power plants: 2-year deadlines; equilibrium payment).

## Modelling choices and readings
* Entry into force: art. 98 "entra em vigor no dia 1 de Junho de 2007" (read from the DB, defined locally).
  Periods in years end on the corresponding day (`Law.Prazos.addMonths`, CC 279 c)); day periods are
  counted as continuous days on `Date.toDays` numbers, the act being in time iff `act ≤ start + n`. The
  decree does not say which counting regime applies (CPA art. 87 may apply to the administrative ones);
  not applied.
* Judgment facts ("afectem", "se justifique", "especialidade adequada") are `Bool` inputs.
* Art. 47: power in kW. The modality is chosen by purpose; the article only bounds the power of each.
* Art. 81: an offence is identified by number (1–3) and letter; revoked letters (2 l), 3 e)) classify nothing.
  The coima frames are those of Lei 50/2006 (`Law.Coimas.Ambiente.t15`). In n.º 6 "montante máximo da coima
  abstracta aplicável" is read as the maximum of the art. 22 frame (unmodified by arts. 23 / 26 Lei 50/2006).
* Art. 85: "um mês a contar da data fixada na decisão" is the window [date, addMonths date 1).
  Amounts in cents.

## Findings
* `exemption89_unbounded`, `exemption89_after_deadline`: depends on the reading. Under art. 89 n.º 6
  the users who applied in time «ficam isentos de aplicação de coima pela utilização não titulada
  até à emissão do respectivo título» (same text in the republication in DL 11/2023, anexo XI).
  Under n.º 3 the alterations imposed «são efectuadas no prazo fixado pela autoridade competente,
  […] só sendo o título emitido após a sua realização». Art. 81 n.º 2 j) punishes «O incumprimento
  dos prazos referidos nos n.os 1 e 3 do artigo 89.º», but does not end the exemption.
  - the exemption ends only with the title: a user who never makes the alterations never gets one,
    and stays exempt from the muito grave coima of art. 81 n.º 3 a) at every date, exposed only to
    the grave offence of n.º 2 j);
  - the exemption presupposes a live procedure and protects only whoever meets the period of n.º 3:
    it ends when that period is missed. No defect.

## Notes (not findings)
* Art. 85 n.º 1 attaches the daily sanction to "cada dia de atraso no pagamento da coima" while its cases
  a)–b) are non-compliance with orders and with information duties; the daily amounts are formalized as written.
* Art. 85 n.º 2: 250 € is both the maximum for natural persons and the minimum for legal persons (contiguous, no gap).
* Art. 47: up to 5 MW both the I&D and the pre-commercial modality are open (`wave_5MW_both`); this is a choice
  by purpose, not a conflict.
* Arts. 89 n.º 1, 90 n.º 6, 91 n.ºs 1, 2, 5 are spent transitional deadlines (2008-06-01 / 2009-06-01), formalized
  because the art. 89 n.º 6 exemption and art. 81 n.º 2 j) still depend on them.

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
open Law.Prazos (addMonths)

/-! ## Common: entry into force and day periods -/

/-- Source: DL 226-A/2007 [decreto] art. 98 (vigor 1900-01-01). "entra em vigor no dia 1 de Junho de 2007". -/
def entradaEmVigor : Date := ⟨2007, 6, 1⟩

/-- An act on day `act` is within a period of `n` continuous days counted from `start` (start day excluded). -/
def withinDays (start act : Date) (n : Nat) : Bool := act.toDays ≤ start.toDays + n

/-! ## Art. 46 — deactivation of abstractions -/

/-- Source: DL 226-A/2007 [decreto] art. 46 (vigor 1900-01-01). An abstraction that lost its function must be
deactivated within 15 days after exploitation ceased (sealing per the authority, not modelled). -/
def prazoDesativacao : Nat := 15

/-- Source: DL 226-A/2007 [decreto] art. 46 (vigor 1900-01-01). Breach of art. 46: function lost and not
deactivated by the 15th day after cessation (`desativada = none`: never deactivated). -/
def breach46 (perdeuFuncao : Bool) (cessacao : Date) (desativada : Option Date) : Bool :=
  perdeuFuncao && match desativada with
    | none => true
    | some d => !withinDays cessacao d prazoDesativacao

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

/-- Source: DL 226-A/2007 [decreto] art. 49 n.º 2 (vigor 1900-01-01). The holder of a wastewater rejection licence
complies iff the insurance / caução is in place within 30 days of issuance (same rule for arts. 62 n.º 5, 70 n.º 2,
72 n.º 2). -/
def seguroEmPrazo (emissao : Date) (apresentado : Option Date) : Bool :=
  match apresentado with
  | none => false
  | some d => withinDays emissao d prazoSeguro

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

/-- Source: DL 226-A/2007 [decreto] art. 66 n.º 4 (vigor 1900-01-01). The promoter communicates a change of the
technical responsible within 30 days, with the proposal of the new one and his termo de responsabilidade. -/
def mudancaComunicada (mudanca : Date) (comunicacao : Option Date) (proposta termo : Bool) : Bool :=
  proposta && termo && match comunicacao with
    | none => false
    | some d => withinDays mudanca d 30

/-- Source: DL 226-A/2007 [decreto] art. 67 n.ºs 2–3 (vigor 1900-01-01). Final inspection at most 30 days after
the applicant's notice of completion; opinion within 20 days of the inspection. -/
def autoridadeEmPrazo (notificacao vistoria parecer : Date) : Bool :=
  withinDays notificacao vistoria 30 && withinDays vistoria parecer 20

/-- Under art. 67 n.ºs 2–3 the opinion is due at the latest 50 days after the notice of completion. -/
theorem parecer_max_50 (n v p : Date) (h : autoridadeEmPrazo n v p = true) :
    p.toDays ≤ n.toDays + 50 := by
  simp only [autoridadeEmPrazo, withinDays, Bool.and_eq_true, decide_eq_true_eq] at h; omega

/-- Source: DL 226-A/2007 [decreto] art. 67 n.º 5 (vigor 1900-01-01). For energy infrastructures a favourable
opinion must be communicated immediately to the DRE / DGEG. -/
def comunicarDGEG (energia parecerFavoravel : Bool) : Bool := energia && parecerFavoravel

/-! ## Arts. 80, 84 — costs borne by the infractor -/

/-- Source: DL 226-A/2007 [decreto] art. 80 n.º 1 (vigor 1900-01-01). Inspection costs are borne by the infractor
whenever there is no title or the conditions of the title were breached. -/
def encargosInfrator (semTitulo incumprimentoCondicoes : Bool) : Bool := semTitulo || incumprimentoCondicoes

/-- Source: DL 226-A/2007 [decreto] art. 80 n.º 2 (vigor 1900-01-01). The infractor pays within at most 15 days
of the notification. -/
def pagamento80EmPrazo (notificacao pagamento : Date) : Bool := withinDays notificacao pagamento 15

/-- Source: DL 226-A/2007 [decreto] art. 80 n.º 4 (vigor 1900-01-01). On divergence of results on the same sample
between the inspecting laboratory and the holder, the Laboratório de Referência do Ambiente analyses it. -/
def analiseLRA (mesmaAmostra resultadosDivergem : Bool) : Bool := mesmaAmostra && resultadosDivergem

/-- Source: DL 226-A/2007 [decreto] art. 84 n.ºs 1–2 (vigor 1900-01-01). After non-compliance with a reposition
order the authority may do the works at the infractor's cost; the expense documents become executive title
if not paid voluntarily within 20 days of notification (`pago = none`: not paid). -/
def tituloExecutivo84 (notificacao hoje : Date) (pago : Option Date) : Bool :=
  !withinDays notificacao hoje 20 && match pago with
    | none => true
    | some d => !withinDays notificacao d 20

/-! ## Art. 81 — classification of offences -/

/-- Source: DL 226-A/2007 [decreto] art. 81 n.ºs 1–3 (vigor 2009-05-30). Class of the offence in number `n` and
letter `l`; revoked letters (n.º 2 l), n.º 3 e)) and non-existent ones give `none`. -/
def classe81 (n : Nat) (l : String) : Option Grav :=
  if n = 1 ∧ l ∈ ["a", "b", "c", "d", "e"] then some .leve
  else if n = 2 ∧ l ∈ ["a", "b", "c", "d", "e", "f", "g", "h", "i", "j"] then some .grave
  else if n = 3 ∧ l ∈ ["a", "b", "c", "d", "f", "g", "h", "i", "j", "l", "m", "n", "o", "p", "q",
      "r", "s", "t", "u"] then some .mg
  else none

/-- Source: DL 226-A/2007 [decreto] art. 81 n.º 4 (vigor 2009-05-30). Attempt and negligence are punishable:
every culpa of `Law.Coimas.Ambiente.Cul` and attempted acts give the frame of the class. -/
def coimaFrame81 (n : Nat) (l : String) (w : Who) (c : Cul) (_tentativa : Bool) :
    Option Law.Coimas.Ambiente.Frame :=
  (classe81 n l).map (fun g => t15 g w c)

/-- Source: DL 226-A/2007 [decreto] art. 81 n.º 6 (vigor 2009-05-30). Publicity may be ordered for every muito grave
condemnation, and for a grave one whose concrete coima exceeds half of the maximum of the abstract frame. -/
def publicidade81 (g : Grav) (w : Who) (c : Cul) (coima : Nat) : Bool :=
  match g with
  | .mg => true
  | .grave => decide ((t15 .grave w c).hi < 2 * coima)
  | .leve => false

/-- Breach of art. 46 is the grave offence of n.º 2 h). -/
theorem art46_is_grave : classe81 2 "h" = some .grave := by decide

/-- For every grave frame the publicity threshold lies strictly inside the frame: the minimum grave coima is never
published, the maximum always may be. -/
theorem publicity_threshold_inside (w : Who) (c : Cul) :
    publicidade81 .grave w c (t15 .grave w c).lo = false ∧
    publicidade81 .grave w c (t15 .grave w c).hi = true := by
  cases w <;> cases c <;> decide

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

/-- Source: DL 226-A/2007 [decreto] art. 89 n.º 5 (vigor 1900-01-01). The water-resources fee is due during the
2-year period whatever the issuance of the title (here: for any day of the period). -/
def taxaDevida89 (hoje : Date) (_tituloEmitido : Bool) : Bool := decide (hoje ≤ prazo89)

/-- Source: DL 226-A/2007 [decreto] art. 81 n.º 2 j) (vigor 2009-05-30), with art. 89 n.ºs 1, 3. Breach of the
deadlines of art. 89 n.ºs 1 / 3 on date `hoje`. -/
def breach89 (u : User89) (hoje : Date) : Bool :=
  (decide (prazo89 < hoje) && !emPrazo89 u) ||
  (u.alteracoesImpostas && decide (u.prazoAlteracoes < hoje) &&
    match u.alteracoesFeitas with
    | none => true
    | some a => decide (u.prazoAlteracoes < a))

/-- Finding that depends on the reading: if the exemption of art. 89 n.º 6 ends only with the title,
a user who applied in time, had alterations imposed and never makes them is never issued a coherent
title, and so is exempt from the coima for unlicensed use at every date. No defect if it protects
only whoever meets the period of n.º 3. -/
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

/-- Source: DL 226-A/2007 [decreto] art. 90 n.ºs 1–2 (vigor 2009-09-23). The decree applies to procedures pending on
entry into force; titles issued under the previous law stay in force as issued. -/
def aplicaRegimeNovo (pendenteEm2007 : Bool) (tituloAnterior : Bool) : Bool := pendenteEm2007 && !tituloAnterior

/-- Source: DL 226-A/2007 [decreto] art. 90 n.º 4 (vigor 2009-09-23). A licence that must become a concession stays
as issued unless the holder requests conversion; the concession term may not exceed what is needed to finish
amortising the investments made under the initial title (years). -/
def conversaoValida (requerida : Bool) (prazoConcessao anosAmortizacaoRestantes : Nat) : Bool :=
  requerida && decide (prazoConcessao ≤ anosAmortizacaoRestantes)

/-- Source: DL 226-A/2007 [decreto] art. 90 n.º 6 (vigor 2009-09-23). Protection-perimeter studies for existing
abstractions within one year of entry into force (ends 2008-06-01). -/
def prazo90_6 : Date := addMonths entradaEmVigor 12

def estudos90EmPrazo (entrega : Date) : Bool := decide (entrega ≤ prazo90_6)

/-! ## Art. 91 — hydro power plants -/

/-- Source: DL 226-A/2007 [decreto] art. 91 n.ºs 1, 2, 5 (vigor 1900-01-01). Concession contracts (and the art. 89
n.º 1 elements) within at most two years of entry into force. -/
def prazo91 : Date := addMonths entradaEmVigor 24

/-- Source: DL 226-A/2007 [decreto] art. 91 n.º 2 (vigor 1900-01-01). The entities may use the water resources
until the end of the period; they must deliver the art. 89 n.º 1 elements and sign the concession in it. -/
def habilitado91 (hoje : Date) (contratoOutorgado : Bool) : Bool := contratoOutorgado || decide (hoje ≤ prazo91)

/-- Source: DL 226-A/2007 [decreto] art. 91 n.ºs 3, 6 (vigor 1900-01-01). The use starts on the entry into force of
DL 183/95 (parameter `inicio183`; the final dates are in Anexo III, absent from the DB); a transfer of rights to the
plant companies requires payment of the economic-financial equilibrium value. -/
def transmissao91Valida (inicio183 inicioContrato : Date) (valorEquilibrioPago : Bool) : Bool :=
  valorEquilibrioPago && decide (inicioContrato = inicio183)

/-- Art. 91 n.º 2 and art. 89 n.º 1 set the same deadline for the art. 89 elements. -/
theorem prazo91_eq_prazo89 : prazo91 = prazo89 := rfl

end Law.Acts.DL_226_A_2007.P014
