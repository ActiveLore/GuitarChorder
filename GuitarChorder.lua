-- @description GuitarChorder
-- @author Flaneurette
-- @version 2.1 (Lua port)
-- @changelog Ported from Python (Tkinter) to Lua (gfx GUI)
-- @provides
--   [main=midi_editor,midi_inlineeditor windows] .
--   [main=midi_editor,midi_inlineeditor linux] .
-- @about
--   GuitarChorder gives you access to all guitar chords. With it, you can draw
--   MIDI guitar chords, with many attack styles from fingerpicking to strumming.
--
-- NOTE: This is a Lua/gfx re-implementation of the original Tkinter-based
-- GuitarChorder script. Reaper's ReaScript Lua API has no Tkinter equivalent,
-- so the GUI is rebuilt using Reaper's built-in `gfx` drawing library with
-- simple custom widgets (spinner, dropdown, button). The chord data,
-- fingerpicking patterns, and MIDI note writing logic are preserved 1:1.

-------------------------------------------------------------------------------
-- Fingerpick patterns
-------------------------------------------------------------------------------

local fingerPick = {
  {2,2,5,4,3,2,5},
  {2,2,3,4,5,4,3},
  {2,2,2,4,2,4,5},
  {2,4,2,4,2,5,4},
  {2,2,4,5,4,3,5},
  {2,2,5,4,3,2,4},
  {2,2,5,2,4,2,4},
  {2,2,4,5,3,4,5},
  {2,2,5,4,3,5,4},
  {2,2,4,2,4,3,2},
  {2,2,4,5,4,5,4},
  {2,2,5,3,4,5,4}
}

-------------------------------------------------------------------------------
-- Chord tables
-- Format: { "Name", note1, note2, note3, ... }
-------------------------------------------------------------------------------

local GuitarChordsA = {
  {'Am',45,52,57,60,64},
  {'Amaj',45,52,57,61,64},
  {'A6',52,57,61,66},
  {'A7',45,52,55,61,64},
  {'A7b5',45,55,61,63},
  {'A7b9',45,52,58,61,67},
  {'A9',45,52,59,61,67},
  {'A11',49,52,59,62,67},
  {'A13',45,55,61,66,69},
  {'A69',45,49,54,59,64},
  {'Aadd9',45,52,57,59,64},
  {'Aaug',45,53,57,61,65},
  {'Ab6',53,60,63,68,72},
  {'Ab7#5',51,56,60,66},
  {'Ab7',51,56,60,66},
  {'Ab7b5',44,54,60,62},
  {'Ab7b9',44,48,54,57},
  {'Ab9',42,46,51,56,60},
  {'Ab11',44,51,54,61,63},
  {'Ab13',44,48,54,56,60},
  {'Ab69',44,48,53,58,63},
  {'Abadd9',46,51,56,60},
  {'Abaug',40,48,52,56,60},
  {'Abdim',50,56,59,65},
  {'Abdim7',47,50,56,59,65},
  {'Abm',44,51,56,59,63},
  {'Abm6',51,56,59,65},
  {'Abm7',54,59,63,68},
  {'Abm7b5',56,62,66,71},
  {'Abm9',42,46,51,56,59},
  {'Abm11',44,47,54,59,61},
  {'Abmaj',0,74},
  {'Abmaj7',51,56,60,67},
  {'Abmaj9',44,48,55,58,63},
  {'Absus2',46,51,56},
  {'Absus4',51,56,61},
  {'Adim',45,51,57,60},
  {'Adim7',51,57,60,66},
  {'Am6',45,52,57,60,66},
  {'Am7',45,52,57,60,67},
  {'Am7b5',51,57,60,67},
  {'Am9',45,55,60,64,71},
  {'Am11',45,48,55,60,62},
  {'Amaj7',45,52,56,61,64},
  {'Amaj9',45,52,59,61,68},
  {'Asus2',45,52,56,59,64},
  {'Asus4',45,52,57,62,64},
  {'A#',46,53,58,62,65},
  {'A#6',46,53,58,62,67},
  {'A#7#5',46,56,62,66},
  {'A7#5',45,52,55,61,64},
  {'A#7',53,58,62,68},
  {'A#7b5',46,56,62,64},
  {'A#7b9',58,62,68,71},
  {'A#9',41,46,50,56,60},
  {'A#11',58,62,68,70,75},
  {'A#13',46,50,56,62,67},
  {'A#69',46,50,55,60,65},
  {'A#add9',41,46,50,58,60},
  {'A#aug',42,46,50,58,62},
  {'A#dim',52,58,61,67},
  {'A#dim7',52,58,61,67},
  {'A#m',46,53,58,61,65},
  {'A#m6',46,53,55,61},
  {'A#m7',46,53,56,61,65},
  {'A#m7b5',46,56,61,64},
  {'A#m9',61,65,72},
  {'A#m11',46,49,56,61,63},
  {'A#maj',46,53,58,62,65},
  {'A#maj7',46,53,57,62},
  {'A#maj9',46,50,57,60,65},
  {'A#sus2',41,46,53,58,60},
  {'A#sus4',53,58,63,65}
}

local GuitarChordsB = {
  {'Bm',47,54,59,62,66},
  {'Bmaj',47,54,59,63,66},
  {'B6',54,59,63,68},
  {'B7',47,51,57,59,66},
  {'B7b5',47,57,63,65},
  {'B7b9',47,51,57,60,66},
  {'B9',47,54,57,63,66},
  {'B11',47,54,59,63},
  {'B13',47,51,57,59,68},
  {'B69',47,51,56,61,66},
  {'Badd9',47,54,59,61,66},
  {'Baug',47,51,55,59},
  {'Bb6',53,58,62,67},
  {'Bb7#5',53,58,62,68},
  {'B7#5',47,51,57,59,66},
  {'Bb7',53,58,62,68},
  {'Bb7b5',46,56,62,64},
  {'Bb7b9',58,62,68,71},
  {'Bb9',46,53,56,62,65},
  {'Bb11',46,53,56,63,68},
  {'Bb13',46,50,56,62,67},
  {'Bb69',46,50,55,60,65},
  {'Bbadd9',41,46,50,58,60},
  {'Bbaug',42,46,50,58,62},
  {'Bbdim',52,58,61,67},
  {'Bbdim7',46,52,55,61,64},
  {'Bbm',41,46,53,58,61},
  {'Bbm6',46,53,55,61},
  {'Bbm7',46,53,56,61,65},
  {'Bbm7b5',46,56,61,64},
  {'Bbm9',61,65,72},
  {'Bbm11',46,49,56,61,63},
  {'Bbmaj',46,53,58,62,65},
  {'Bbmaj7',46,53,57,62},
  {'Bbmaj9',48,53,58,62,69},
  {'Bbsus2',53,58,60,65},
  {'Bbsus4',53,58,63,65},
  {'Bdim',47,53,59,62},
  {'Bdim7',50,56,59,65},
  {'Bm6',54,59,62,68},
  {'Bm7',47,54,57,62,66},
  {'Bm7b5',41,47,53,57,62},
  {'Bm9',47,50,57,61,66},
  {'Bm11',47,50,57,59,64},
  {'Bmaj7',47,54,58,63},
  {'Bmaj9',47,51,58,61,66},
  {'Bsus2',49,54,59,66},
  {'Bsus4',54,59,64,66}
}

local GuitarChordsC = {
  {'Cm',48,55,60,63,67},
  {'Cmaj',48,52,55,60,64},
  {'C6',45,52,57,60,67},
  {'C7',48,52,58,60,64},
  {'C7b5',48,54,58,64},
  {'C7b9',48,52,58,61,64},
  {'C9',48,55,58,64,67},
  {'C11',48,55,58,65,67},
  {'C13',48,55,58,64,69},
  {'C69',48,52,57,62,67},
  {'Cadd9',48,52,55,62,64},
  {'Caug',52,56,60,68},
  {'Cdim',51,57,60,66},
  {'Cdim7',51,57,60,66},
  {'Cm6',51,57,60,67},
  {'Cm7',48,55,58,63,67},
  {'Cm7b5',48,54,58,63},
  {'Cm9',48,51,58,62,67},
  {'Cm11',48,55,58,65},
  {'Cmaj7',48,52,55,59,64},
  {'Cmaj9',48,50,55,59,64},
  {'Csus2',48,50,55,60},
  {'Csus4',53,55,60,67},
  {'C#',53,56,61,65},
  {'C#6',53,58,61,68},
  {'C#7#5',49,53,57,59},
  {'C7#5',48,52,58,60,64},
  {'C#7',53,59,61,68},
  {'C#7b5',43,53,59,61},
  {'C#7b9',49,53,59,62,68},
  {'C#9',49,56,61,63,68},
  {'C#11',49,53,59,61,66},
  {'C#13',49,56,59,65,70},
  {'C#69',49,53,58,63,68},
  {'C#add9',41,51,56,61,65},
  {'C#aug',49,53,57,61},
  {'C#dim',52,58,61,67},
  {'C#dim7',52,58,61,67},
  {'C#m',52,56,61,64},
  {'C#m6',49,52,58,61,68},
  {'C#m7',52,59,61,68},
  {'C#m7b5',47,52,55,61,64},
  {'C#m9',40,47,51,56,61},
  {'C#m11',49,52,59,63,66},
  {'C#maj',53,56,61,65},
  {'C#maj7',49,53,56,60,65},
  {'C#maj9',49,51,56,60,65},
  {'C#sus2',51,56,61},
  {'C#sus4',56,61,66,68}
}

local GuitarChordsD = {
  {'Dm',50,57,62,65},
  {'Dmaj',50,57,62,66},
  {'D6',45,50,57,59,66},
  {'D7',50,57,60,66},
  {'D7b5',50,56,60,66},
  {'D7b9',50,54,60,63,69},
  {'D9',50,57,60,66,69},
  {'D11',50,54,60,61,66},
  {'D13',50,57,60,66,71},
  {'D69',50,54,59,64,69},
  {'Dadd9',50,57,62,64},
  {'Daug',50,58,62,66},
  {'Db6',46,53,56,61,65},
  {'Db7#5',53,59,61,68},
  {'Db7',53,59,61,68},
  {'Db7b5',43,53,59,61},
  {'Db7b9',49,53,59,62,68},
  {'Db9',41,47,51,56,61},
  {'Db11',49,53,59,61,66},
  {'Db13',49,56,59,65,70},
  {'Db69',49,53,58,63,68},
  {'Dbadd9',41,51,56,61,65},
  {'Dbaug',41,45,53,57,61},
  {'Dbdim',52,58,61,67},
  {'Dbdim7',46,52,55,61,64},
  {'Dbm',52,56,61,64},
  {'Dbm6',49,52,58,61,68},
  {'Dbm7',52,59,61,68},
  {'Dbm7b5',47,52,55,61,64},
  {'Dbm9',40,47,51,56,61},
  {'Dbm11',49,52,59,63,66},
  {'Dbmaj',53,56,61,65},
  {'Dbmaj7',49,53,56,60,65},
  {'Dbmaj9',49,51,56,60,65},
  {'Dbsus2',56,61,63,68},
  {'Dbsus4',56,61,66,68},
  {'Ddim',50,56,59,65},
  {'Ddim7',47,50,56,59,65},
  {'Dm6',47,50,57,59,65},
  {'Dm7',50,57,60,65},
  {'Dm7b5',50,56,60,65},
  {'Dm9',53,57,60,64},
  {'Dm11',50,53,60,62,67},
  {'Dmaj7',50,57,61,66},
  {'Dmaj9',50,52,57,61,66},
  {'Dsus2',40,45,50,57,62},
  {'Dsus4',50,57,62,67},
  {'D#',55,58,63,67},
  {'D#6',48,55,58,63,67},
  {'D#7#5',51,59,61,67},
  {'D7#5',50,57,60,66},
  {'D#7',51,58,61,67},
  {'D#7b5',51,57,61,68},
  {'D#7b9',51,55,61,64},
  {'D#9',43,46,51,55,61},
  {'D#11',51,55,61,63,68},
  {'D#13',51,55,61,67,72},
  {'D#69',51,55,60,65},
  {'D#add9',43,46,51,55,65},
  {'D#aug',43,47,51,55,59},
  {'D#dim',51,57,60,66},
  {'D#dim7',51,57,60,66},
  {'D#m',54,58,63,66},
  {'D#m6',51,58,60,66},
  {'D#m7',51,58,61,66},
  {'D#m7b5',51,57,61,66},
  {'D#m9',42,46,51,58,61},
  {'D#m11',51,54,61,65,68},
  {'D#maj',55,58,63,67},
  {'D#maj7',51,58,62,67},
  {'D#maj9',51,55,62,65},
  {'D#sus2',41,46,51,58,65},
  {'D#sus4',51,58,63,68}
}

local GuitarChordsE = {
  {'Em',40,47,52,55,59},
  {'Emaj',40,47,52,56,59},
  {'E6',61,66,70,75},
  {'E7',40,47,52,56,62},
  {'E7b5',46,50,56,62,64},
  {'E7b9',40,47,50,56,59},
  {'E9',52,59,62,68,71},
  {'E11',41,46,51,56,61},
  {'E13',40,47,50,56,61},
  {'E69',47,52,56,61,66},
  {'Eadd9',40,54,56,59,64},
  {'Eaug',40,48,52,56},
  {'Eb6',48,55,58,63,67},
  {'Eb7#5',51,58,61,67},
  {'E7#5',40,47,52,56,62},
  {'Eb7',51,58,61,67},
  {'Eb7b5',51,57,61,67},
  {'Eb7b9',51,55,61,64},
  {'Eb9',46,51,58,63,65},
  {'Eb11',51,55,61,63,68},
  {'Eb13',51,55,61,67,72},
  {'Eb69',51,55,60,65},
  {'Ebadd9',43,46,51,55,65},
  {'Ebaug',43,47,51,55,59},
  {'Ebdim',42,45,51,57,66},
  {'Ebdim7',51,57,60,66},
  {'Ebm',54,58,63,66},
  {'Ebm6',51,58,60,66},
  {'Ebm7',51,58,61,66},
  {'Ebm7b5',51,57,61,66},
  {'Ebm9',42,46,51,58,61},
  {'Ebm11',51,54,61,65,68},
  {'Ebmaj',55,58,63,67},
  {'Ebmaj7',51,58,62,67},
  {'Ebmaj9',51,55,62,65},
  {'Ebsus2',41,46,51,58,65},
  {'Ebsus4',51,58,63,68},
  {'Edim',52,58,61,67},
  {'Edim7',46,52,55,61,64},
  {'Em6',40,47,52,55,61},
  {'Em7',40,47,52,55,62},
  {'Em7b5',52,58,62,67},
  {'Em9',40,47,54,55,59},
  {'Em11',40,47,50,57,59},
  {'Emaj7',40,47,51,56,59},
  {'Emaj9',40,47,51,56,59},
  {'Esus2',47,54,59,64},
  {'Esus4',40,47,52,57,59}
}

local GuitarChordsF = {
  {'Fm',41,48,53,56,60},
  {'Fmaj',45,53,57,60,65},
  {'F7',41,48,51,57,60},
  {'F7b5',41,51,57,59},
  {'F7b9',53,57,63,66},
  {'F9',43,45,53,57,60},
  {'F11',41,48,51,58,60},
  {'F13',41,45,51,58,62},
  {'F69',41,45,50,55,60},
  {'Fadd9',43,53,57,60,65},
  {'Faug',53,61,65,69},
  {'Fdim',50,56,59,65},
  {'Fdim7',47,50,56,59,65},
  {'Fm6',50,56,60,65},
  {'Fm7',41,48,51,56,60},
  {'Fm7b5',53,59,63,68},
  {'Fm9',51,56,60,67},
  {'Fm11',53,58,63,68},
  {'Fmaj7',48,53,57,60,64},
  {'Fmaj9',40,45,53,55,60},
  {'Fsus2',48,53,55,60,65},
  {'Fsus4',53,58,60,65},
  {'F#',42,49,54,58,61},
  {'F#6',51,58,61,66},
  {'F#7#5',42,52,58,62},
  {'F#7',54,58,61,64},
  {'F#7b5',42,52,58,60},
  {'F#7b9',42,46,52,55,61},
  {'F#9',42,49,52,58,61},
  {'F#11',42,49,52,59,61},
  {'F#13',42,49,52,58,63},
  {'F#69',42,46,51,56,61},
  {'F#add9',42,46,56,61,66},
  {'F#aug',42,46,50,58,62},
  {'F#dim',51,57,60,66},
  {'F#dim7',51,57,60,66},
  {'F#m',42,49,54,57,61},
  {'F#m6',51,57,61,66},
  {'F#m7',52,57,61,66},
  {'F#m7b5',52,57,60,66},
  {'F#m9',43,45,53,56,61},
  {'F#m11',42,45,52,57,59},
  {'F#maj',42,49,54,58,61},
  {'F#maj7',54,58,61,65},
  {'F#maj9',42,53,58,68},
  {'F#sus2',42,56,61,66},
  {'F#sus4',54,59,61,66},
  {'F6',48,53,57,62},
  {'F7#5',41,48,51,57,60}
}

local GuitarChordsG = {
  {'Gm',43,50,55,58,62},
  {'Gmaj',43,47,50,55,59},
  {'G7',43,47,50,55,59},
  {'G7b5',43,53,59,61},
  {'G7b9',43,47,50,56,59},
  {'G9',43,50,57,59,65},
  {'G11',43,50,57,60,65},
  {'G13',43,47,53,55,59},
  {'G69',43,50,57,59,64},
  {'Gadd9',43,50,59,62,69},
  {'Gaug',55,63,67,71},
  {'Gb6',51,58,61,66},
  {'Gb7#5',54,58,61,64},
  {'Gb7',54,58,61,64},
  {'Gb7b5',42,52,58,60},
  {'Gb7b9',42,46,52,55,61},
  {'Gb9',46,52,56,61,66},
  {'Gb11',42,46,52,56,59},
  {'Gb13',42,49,52,58,63},
  {'Gb69',42,46,51,56,61},
  {'Gbadd9',42,46,56,61,66},
  {'Gbaug',42,46,50,58,62},
  {'Gbdim',51,57,60,66},
  {'Gbdim7',51,57,60,66},
  {'Gbm',42,49,54,57,61},
  {'Gbm6',42,51,57,61,66},
  {'Gbm7',52,57,61,66},
  {'Gbm7b5',45,52,57,60,66},
  {'Gbm9',42,45,52,56,61},
  {'Gbm11',42,45,52,57,59},
  {'Gbmaj',42,49,54,58,61},
  {'Gbmaj7',54,58,61,65},
  {'Gbmaj9',42,53,58,68},
  {'Gbsus2',42,56,61,66},
  {'Gbsus4',54,59,61,66},
  {'Gdim',55,61,64,67},
  {'Gdim7',46,52,55,61,64},
  {'G6',43,50,55,59,64},
  {'Gm6',52,58,62,67},
  {'Gm7',43,50,53,58,62},
  {'Gm7b5',55,61,65,70},
  {'Gm9',43,50,53,58,62},
  {'Gm11',43,46,53,58,60},
  {'Gmaj7',55,59,62,66},
  {'Gmaj9',42,47,55,57,62},
  {'Gsus2',45,50,55,62,67},
  {'Gsus4',43,50,55,60,62},
  {'G#',44,51,56,60,63},
  {'G#6',51,56,60,65},
  {'G#7#5',44,54,60,64},
  {'G#7',51,56,60,66},
  {'G#7b5',44,54,60,62},
  {'G#7b9',44,48,54,57},
  {'G#9',42,46,51,56,60},
  {'G#11',44,48,51,56,61},
  {'G#13',44,48,54,56,60},
  {'G#69',44,48,53,58,63},
  {'G#add9',46,51,56,60},
  {'G#aug',40,48,52,56,60},
  {'G#dim',43,47,50,55,59},
  {'G#dim7',50,56,59,65},
  {'G#m',44,51,56,59,63},
  {'G#m6',51,56,59,65},
  {'G#m7',54,59,63,68},
  {'G#m7b5',56,62,66,71},
  {'G#m9',42,46,51,56,59},
  {'G#m11',44,47,54,59,61},
  {'G#maj',44,51,56,60,63},
  {'G#maj7',51,56,60,67},
  {'G#maj9',44,48,55,58,63},
  {'G#sus2',46,51,56},
  {'G#sus4',51,56,61,68},
  {'G7#5',43,47,50,55,59}
}

local strumPat = {
  'Even','DOWN Slow','DOWN Fast','UP Slow','UP Fast',
  'Fingerpick 1','Fingerpick 2','Fingerpick 3','Fingerpick 4','Fingerpick 5',
  'Fingerpick 6','Fingerpick 7','Fingerpick 8','Fingerpick 9','Fingerpick 10',
  'Fingerpick 11','Fingerpick 12'
}

local posOptions = {"0","1","2","3","4","5","6","7"}

-------------------------------------------------------------------------------
-- Consolidated per-letter data
-------------------------------------------------------------------------------

local LETTERS = {'A', 'B', 'C', 'D', 'E', 'F', 'G'}
local CHORD_LISTS = {GuitarChordsA, GuitarChordsB, GuitarChordsC, GuitarChordsD,
                     GuitarChordsE, GuitarChordsF, GuitarChordsG}

-- ENTRY_STRUCTURES[i] = { letter..':', chordName1, chordName2, ... }
local ENTRY_STRUCTURES = {}
for i, chords in ipairs(CHORD_LISTS) do
  local names = {LETTERS[i] .. ':'}
  for _, entry in ipairs(chords) do
    names[#names + 1] = entry[1]
  end
  ENTRY_STRUCTURES[i] = names
end

-------------------------------------------------------------------------------
-- Pattern / chord-building helpers (direct translation of Python functions)
-------------------------------------------------------------------------------

-- Returns step, direction, fingerpick indices table (or nil)
local function pattern_step(pat_index)
  -- pat_index is 0-based (matches Python's Combobox.current())
  if pat_index == 1 then
    return 240, 0, nil      -- DOWN Slow
  elseif pat_index == 2 then
    return 120, 0, nil      -- DOWN Fast
  elseif pat_index == 3 then
    return 240, 1, nil      -- UP Slow
  elseif pat_index == 4 then
    return 120, 1, nil      -- UP Fast
  elseif pat_index >= 5 and pat_index <= 16 then
    return 240, 2, fingerPick[pat_index - 5 + 1]   -- Fingerpick 1-12 (Lua is 1-based)
  end
  return 0, 0, nil          -- Even / unrecognized
end

-- chord_entry: table like {"Am", 45, 52, 57, 60, 64}
-- Returns chord_array (1-based Lua table), range_start, range_end
-- range_start/range_end mirror Python's usage as *0-based* index offsets
-- into chord_array (note: chord_array here is a 1-based table, so we adapt
-- the loop bounds instead of slicing exactly like Python's chord_entry[::-1]).
local function build_chord_array(chord_entry, direction, arr_idx)
  if direction == 0 then
    -- forward, skip index 1 (the chord name) -> notes start at 2
    return chord_entry, 2, 1   -- (range_start=2 means "start from element 2"; range_end=1 means "exclude last 0 elements" -- see write_chord_notes)
  elseif direction == 2 then
    -- fingerpicked reorder: chord_entry[idx] where idx are 1-based note offsets
    -- Python: chord_entry[idx-1] for idx in arr_idx  (idx was itself 1-based index
    -- into the *note* list which started right after the name, i.e. chord_entry[1:])
    -- chord_entry[idx-1] means: name is index0, note1 is index1... so idx-1 refers
    -- directly into python list. In Lua (1-based), chord_entry[1] is name,
    -- chord_entry[2] is first note. So the equivalent element for a given
    -- fingerpick "idx" is chord_entry[idx] (since python idx-1 with 0-based name
    -- at 0 = lua idx with 1-based name at 1... let's just be consistent below)
    local reordered = {}
    for _, idx in ipairs(arr_idx) do
      reordered[#reordered + 1] = chord_entry[idx]  -- chord_entry[1] = name (unused idx=1 won't occur meaningfully)
    end
    return reordered, 1, 0
  else
    -- reversed (name ends up last) -- build reversed copy of full chord_entry
    local reversed_arr = {}
    local n = #chord_entry
    for i = 1, n do
      reversed_arr[i] = chord_entry[n - i + 1]
    end
    return reversed_arr, 1, 1
  end
end

-- Writes notes using FNG_* functions.
-- chord_array: 1-based Lua table
-- range_start, range_end: 1-based start index and number of elements to
-- exclude from the end (mirrors python's chord_array[range_start: len-range_end])
local function write_chord_notes(midi_take, channel, velocity, position, length,
                                  selected, chord_array, range_start, range_end, step)
  local last_index = #chord_array - range_end
  for i = range_start, last_index do
    if i == range_start then
      addNote(midi_take, channel, velocity, position, math.floor(chord_array[i]), length, selected)
    else
      local offset = i - range_start
      addNote(midi_take, channel, velocity,
              math.floor(position + step * offset),
              math.floor(chord_array[i]),
              math.floor(length - step * offset),
              selected)
    end
  end
end

-------------------------------------------------------------------------------
-- FNG / MIDI helper wrappers (same as Python originals)
-------------------------------------------------------------------------------

function getActTakeInEditor()
  return reaper.MIDIEditor_GetTake(reaper.MIDIEditor_GetActive())
end

function allocateMIDITake(take)
  return reaper.FNG_AllocMidiTake(take)
end

function freeMIDITake(midiTake)
  reaper.FNG_FreeMidiTake(midiTake)
end

function selAllNotesTselection(command_id, islistviewcommand)
  command_id = command_id or 40746
  islistviewcommand = islistviewcommand or 0
  reaper.MIDIEditor_LastFocused_OnCommand(command_id, islistviewcommand == 1)
end

function deleteSelectedNotes(command_id, islistviewcommand)
  command_id = command_id or 40002
  islistviewcommand = islistviewcommand or 0
  reaper.MIDIEditor_LastFocused_OnCommand(command_id, islistviewcommand == 1)
end

function selAllNotes(command_id, islistviewcommand)
  command_id = command_id or 40003
  islistviewcommand = islistviewcommand or 0
  reaper.MIDIEditor_LastFocused_OnCommand(command_id, islistviewcommand == 1)
end

function addNote(midiTake, ch, vel, pos, pitch, length, sel)
  local ok, midiNote = pcall(function()
    local note = reaper.FNG_AddMidiNote(midiTake)
    reaper.FNG_SetMidiNoteIntProperty(note, "CHANNEL", ch)
    reaper.FNG_SetMidiNoteIntProperty(note, "VELOCITY", vel)
    reaper.FNG_SetMidiNoteIntProperty(note, "POSITION", pos)
    reaper.FNG_SetMidiNoteIntProperty(note, "PITCH", pitch)
    reaper.FNG_SetMidiNoteIntProperty(note, "LENGTH", length)
    reaper.FNG_SetMidiNoteIntProperty(note, "SELECTED", sel)
    return note
  end)
  if not ok then
    reaper.ShowConsoleMsg('Could not draw notes!\n')
    return nil
  end
  return midiNote
end

-------------------------------------------------------------------------------
-- Minimal GUI framework built on gfx (replaces Tkinter widgets)
-------------------------------------------------------------------------------

local FONT_SIZE = 14
local ROW_H = 26
local WIN_W = 380
local WIN_H = 60 + ROW_H * 8 + 20

-- state: per-letter row = { pos = number, chord_index = number (0-based like python current()),
--                           pat_index = number (0-based) }
local rows = {}
for i = 1, #LETTERS do
  rows[i] = { pos = 0, chord_index = 0, pat_index = 0 }
end

-- Simple dropdown state: which dropdown (if any) is currently open
local openDropdown = nil  -- {rowIndex=, kind="chord"/"pat", options={}, x=,y=,w=,h=}

local function clamp(v, lo, hi)
  if v < lo then return lo elseif v > hi then return hi else return v end
end

-------------------------------------------------------------------------------
-- Widget drawing helpers
-------------------------------------------------------------------------------

local function drawButton(x, y, w, h, label, hovered)
  if hovered then
    gfx.set(0.35, 0.55, 0.75, 1)
  else
    gfx.set(0.25, 0.45, 0.65, 1)
  end
  gfx.rect(x, y, w, h, true)
  gfx.set(1, 1, 1, 1)
  gfx.x = x + 6
  gfx.y = y + (h - gfx.texth) / 2
  gfx.drawstr(label)
end

local function pointInRect(mx, my, x, y, w, h)
  return mx >= x and mx <= x + w and my >= y and my <= y + h
end

local function drawSpinner(x, y, w, h, value, minV, maxV, hovered)
  gfx.set(1, 1, 1, 1)
  gfx.rect(x, y, w, h, true)
  gfx.set(0, 0, 0, 1)
  gfx.rect(x, y, w, h, false)
  gfx.x = x + 4
  gfx.y = y + (h - gfx.texth) / 2
  gfx.drawstr(tostring(value))
  -- up/down arrows on the right
  local arrowW = 14
  gfx.set(0.8, 0.8, 0.8, 1)
  gfx.rect(x + w - arrowW, y, arrowW, h/2, true)
  gfx.rect(x + w - arrowW, y + h/2, arrowW, h/2, true)
  gfx.set(0, 0, 0, 1)
  gfx.x = x + w - arrowW + 3; gfx.y = y + 1
  gfx.drawstr("+")
  gfx.x = x + w - arrowW + 3; gfx.y = y + h/2 + 1
  gfx.drawstr("-")
  return { upRect = {x + w - arrowW, y, arrowW, h/2},
           downRect = {x + w - arrowW, y + h/2, arrowW, h/2} }
end

local function drawCombobox(x, y, w, h, label)
  gfx.set(1, 1, 1, 1)
  gfx.rect(x, y, w, h, true)
  gfx.set(0, 0, 0, 1)
  gfx.rect(x, y, w, h, false)
  gfx.x = x + 4
  gfx.y = y + (h - gfx.texth) / 2
  gfx.drawstr(label)
  -- little arrow marker
  gfx.x = x + w - 14
  gfx.drawstr("v")
end

-------------------------------------------------------------------------------
-- Main draw / logic
-------------------------------------------------------------------------------

local function currentChordName(rowIndex)
  local names = ENTRY_STRUCTURES[rowIndex]
  local idx = rows[rowIndex].chord_index
  return names[idx + 1]  -- +1 because chord_index is 0-based (name/header at 0)
end

local function currentPatName(rowIndex)
  local idx = rows[rowIndex].pat_index
  return strumPat[idx + 1]
end

-- Rects storage for hit-testing, rebuilt every frame
local widgetRects = {}

local function drawGUI()
  gfx.set(0.79, 0.81, 0.81, 1)  -- background (~ #c9cfcf)
  gfx.rect(0, 0, gfx.w, gfx.h, true)

  gfx.setfont(1, "Arial", FONT_SIZE)

  local marginX = 10
  local colPosX = marginX
  local colChordX = colPosX + 60
  local colPatX = colChordX + 140
  local rowY = 40

  gfx.set(0, 0, 0, 1)
  gfx.x = colPosX; gfx.y = 15; gfx.drawstr("Pos")
  gfx.x = colChordX; gfx.y = 15; gfx.drawstr("Chord")
  gfx.x = colPatX; gfx.y = 15; gfx.drawstr("Attack")

  widgetRects = {}

  local mx, my = gfx.mouse_x, gfx.mouse_y

  for i = 1, #LETTERS do
    local y = rowY + (i - 1) * ROW_H

    -- Position combobox
    local posW, posH = 50, 22
    drawCombobox(colPosX, y, posW, posH, posOptions[rows[i].pos + 1])
    widgetRects[#widgetRects+1] = { kind = "posCombo", row = i,
                                     rect = {colPosX, y, posW, posH} }

    -- Chord combobox
    local comboW, comboH = 130, 22
    drawCombobox(colChordX, y, comboW, comboH, currentChordName(i))
    widgetRects[#widgetRects+1] = { kind = "chordCombo", row = i,
                                     rect = {colChordX, y, comboW, comboH} }

    -- Pattern combobox
    local patW, patH = 140, 22
    drawCombobox(colPatX, y, patW, patH, currentPatName(i))
    widgetRects[#widgetRects+1] = { kind = "patCombo", row = i,
                                     rect = {colPatX, y, patW, patH} }
  end

  -- Draw chords button
  local btnW, btnH = 150, 28
  local btnX = (gfx.w - btnW) / 2
  local btnY = rowY + #LETTERS * ROW_H + 15
  local hovered = pointInRect(mx, my, btnX, btnY, btnW, btnH)
  drawButton(btnX, btnY, btnW, btnH, "Draw chords", hovered)
  widgetRects[#widgetRects+1] = { kind = "drawButton",
                                   rect = {btnX, btnY, btnW, btnH} }

  -- Draw open dropdown (on top of everything else)
  if openDropdown then
    local d = openDropdown
    local itemH = d.itemH
    local maxVisible = d.maxVisible
    local total = #d.options
    local visibleCount = math.min(total, maxVisible)
    local listH = visibleCount * itemH

    gfx.set(1, 1, 1, 1)
    gfx.rect(d.x, d.y, d.w, listH, true)
    gfx.set(0, 0, 0, 1)
    gfx.rect(d.x, d.y, d.w, listH, false)

    for row = 0, visibleCount - 1 do
      local idx = d.scrollOffset + row + 1  -- 1-based index into d.options
      if idx > total then break end
      local optText = d.options[idx]
      local iy = d.y + row * itemH

      if pointInRect(mx, my, d.x, iy, d.w, itemH) then
        gfx.set(0.7, 0.85, 1, 1)
        gfx.rect(d.x, iy, d.w, itemH, true)
        gfx.set(0, 0, 0, 1)
      else
        gfx.set(0, 0, 0, 1)
      end
      gfx.x = d.x + 4; gfx.y = iy + 2
      gfx.drawstr(optText)
    end

    -- Scrollbar indicator (optional visual aid) if list is scrollable
    if total > maxVisible then
      local barX = d.x + d.w - 6
      local barH = listH * (visibleCount / total)
      local barY = d.y + listH * (d.scrollOffset / total)
      gfx.set(0.5, 0.5, 0.5, 1)
      gfx.rect(barX, barY, 4, barH, true)
    end
  end
end
-------------------------------------------------------------------------------
-- Mouse handling
-------------------------------------------------------------------------------

local lastMouseState = 0

local function openDropdownFor(kind, rowIndex, rect)
  local options
  if kind == "chordCombo" then
    options = ENTRY_STRUCTURES[rowIndex]
  elseif kind == "patCombo" then
    options = strumPat
  else
    options = posOptions
  end

  local itemH = 20
  local maxVisible = 12
  local visibleCount = math.min(#options, maxVisible)
  local listH = visibleCount * itemH

  local belowY = rect[2] + rect[4]
  local fitsBelow = (belowY + listH) <= gfx.h

  local dropY
  if fitsBelow then
    dropY = belowY
  else
    dropY = rect[2] - listH
    if dropY < 0 then dropY = 0 end
  end

  openDropdown = {
    rowIndex = rowIndex,
    kind = kind,
    options = options,
    x = rect[1], y = dropY, w = math.max(rect[3], 140),
    itemH = itemH,
    maxVisible = maxVisible,
    scrollOffset = 0   -- index (0-based) of first visible item
  }
end

local function handleDropdownClick(mx, my)
  local d = openDropdown
  local itemH = 20
  for idx, _ in ipairs(d.options) do
    if idx > 12 then break end
    local iy = d.y + (idx - 1) * itemH
    if pointInRect(mx, my, d.x, iy, d.w, itemH) then
      if d.kind == "chordCombo" then
        rows[d.rowIndex].chord_index = idx - 1
      elseif d.kind == "patCombo" then
        rows[d.rowIndex].pat_index = idx - 1
      else -- posCombo
        rows[d.rowIndex].pos = idx - 1   -- posOptions is "0".."7", 0-based to match
      end
      openDropdown = nil
      return true
    end
  end
  openDropdown = nil
  return true
end


local function handleMouseClick(mx, my)
  if openDropdown then
    handleDropdownClick(mx, my)
    return
  end

  for _, w in ipairs(widgetRects) do
    if w.kind == "posCombo" then
      if pointInRect(mx, my, w.rect[1], w.rect[2], w.rect[3], w.rect[4]) then
        openDropdownFor("posCombo", w.row, w.rect)
        return
      end
    elseif w.kind == "chordCombo" then
      if pointInRect(mx, my, w.rect[1], w.rect[2], w.rect[3], w.rect[4]) then
        openDropdownFor("chordCombo", w.row, w.rect)
        return
      end
    elseif w.kind == "patCombo" then
      if pointInRect(mx, my, w.rect[1], w.rect[2], w.rect[3], w.rect[4]) then
        openDropdownFor("patCombo", w.row, w.rect)
        return
      end
    elseif w.kind == "drawButton" then
      if pointInRect(mx, my, w.rect[1], w.rect[2], w.rect[3], w.rect[4]) then
        drawMidiChords()
        return
      end
    end
  end
end

-------------------------------------------------------------------------------
-- Core "Draw chords" logic (direct translation of G._draw_midi)
-------------------------------------------------------------------------------

function drawMidiChords()
  local channel = 1
  local velocity = 96
  local length = 1920
  local steps = 1920
  local selected = 1
  local position = 0

  selAllNotesTselection()
  deleteSelectedNotes()

  local take = getActTakeInEditor()
  if not take then
    reaper.ShowConsoleMsg("No active MIDI take in editor!\n")
    return
  end
  local midiTake = allocateMIDITake(take)

  -- Build slots (mirrors python's per-row state gathering)
  local slots = {}
  for i = 1, #LETTERS do
    slots[i] = {
      chords = CHORD_LISTS[i],
      chord_index = rows[i].chord_index,  -- 0-based (0 = header ":" no chord selected)
      pos = rows[i].pos,
      pat_index = rows[i].pat_index,
    }
  end

  local barlen = 1
  for _, s in ipairs(slots) do
    if s.chord_index > 0 then barlen = barlen + 1 end
  end

  for j = 1, barlen - 1 do
    for _, s in ipairs(slots) do
      if j == s.pos then
        if s.chord_index > 0 then
          local step, direction, arr_idx = pattern_step(s.pat_index)
          -- chord_index is 0-based in "combobox.current()" terms, where index 0
          -- was the header. python: s['chords'][s['chord_index'] - 1]
          -- Lua chords table is 1-based, so chord_entry = chords[chord_index]
          local chord_entry = s.chords[s.chord_index]
          local chord_array, range_start, range_end = build_chord_array(chord_entry, direction, arr_idx)
          write_chord_notes(midiTake, channel, velocity, position, length, selected,
                             chord_array, range_start, range_end, step)
        end
      end
    end
    position = position + steps
  end

  freeMIDITake(midiTake)
  reaper.UpdateArrange()
end

-------------------------------------------------------------------------------
-- gfx main loop
-------------------------------------------------------------------------------

local function guiLoop()
  drawGUI()

  local mouseState = gfx.mouse_cap
  if (mouseState & 1) == 1 and lastMouseState == 0 then
    handleMouseClick(gfx.mouse_x, gfx.mouse_y)
  end
  lastMouseState = (mouseState & 1)

  -- Mouse wheel scrolling for open dropdown
  if openDropdown and gfx.mouse_wheel ~= 0 then
    local d = openDropdown
    local total = #d.options
    local maxScroll = math.max(0, total - d.maxVisible)
    local delta = gfx.mouse_wheel > 0 and -1 or 1
    d.scrollOffset = clamp(d.scrollOffset + delta, 0, maxScroll)
    gfx.mouse_wheel = 0  -- reset so it doesn't keep scrolling
  end

  local char = gfx.getchar()
  if char >= 0 then
    gfx.update()
    reaper.defer(guiLoop)
  end
end

-------------------------------------------------------------------------------
-- Init
-------------------------------------------------------------------------------

local function init()
  gfx.clear = reaper.ColorToNative(217, 228, 228)
  gfx.init("Guitar Chorder", WIN_W, WIN_H, 0, 300, 300)
  gfx.setfont(1, "Arial", FONT_SIZE)
  guiLoop()
end

init()
