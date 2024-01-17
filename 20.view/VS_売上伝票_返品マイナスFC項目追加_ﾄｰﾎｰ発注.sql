IF EXISTS (SELECT * FROM dbo.sysobjects WHERE id = object_id(N'[dbo].[VS_”„ã“`•[_•Ô•iÏ²Å½FC€–Ú’Ç‰Á_Ä°Î°”­’]') AND OBJECTPROPERTY(id, N'IsView') = 1)
    DROP VIEW [dbo].[VS_”„ã“`•[_•Ô•iÏ²Å½FC€–Ú’Ç‰Á_Ä°Î°”­’]
GO

SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO


CREATE VIEW [VS_”„ã“`•[_•Ô•iÏ²Å½FC€–Ú’Ç‰Á_Ä°Î°”­’]
AS
/************************************************************************
 *  ƒIƒuƒWƒFƒNƒg: [VS_”„ã“`•[_•Ô•iÏ²Å½FC€–Ú’Ç‰Á_Ä°Î°”­’]
 *  ”õl        : 
 *  XV—š—ð    : Rev 24.1.17  V2A9-861 ƒg[ƒz[—l”ƒŠ|ƒVƒXƒeƒ€i2ŽŸƒtƒF[ƒYjis-1263j@by ŽR‰º
 ************************************************************************/

SELECT 
    S_”„ã“`•[HF.Šé‹ÆCD,
    M_Šé‹Æ.Šé‹Æ—ªÌ, 
    S_”„ã“`•[HF.Šé‹Æ“`•[”Ô†,
    S_”„ã“`•[HF.Œ³Šé‹Æ“`•[”Ô†,
    S_”„ã“`•[HF.Žd“üæŠé‹Æ“`•[”Ô†,
    S_”„ã“`•[HF.“X•ÜCD,
    M_“X•Ü.“X•Ü–¼Ì,
    M_“X•Ü.FCµ°Å°Šé‹ÆCD,
    CASE WHEN M_“X•Ü.FCµ°Å°Šé‹ÆCD = 0 THEN '' ELSE WM_FCµ°Å°Šé‹Æ.Šé‹Æ—ªÌ END FCµ°Å°Šé‹Æ–¼Ì,
    S_”„ã“`•[HF.•”–åCD,
    M_•”–å.•”–å–¼Ì, 
    S_”„ã“`•[HF.Žd“üæCD, 
    S_”„ã“`•[HF.Žd“üæ‰c‹ÆŠCD ‰c‹ÆŠCD, 
    M_Žd“üæ‰c‹ÆŠ.‰c‹ÆŠ–¼Ì, 
    S_”„ã“`•[HF.‰È–ÚCD, 
    M_‰È–Ú.‰È–Ú–¼Ì, 
    S_”„ã“`•[HF.”­’“ú, 
    S_”„ã“`•[HF.o‰×“ú,
    S_”„ã“`•[HF.”„ã“ú,
    S_”„ã“`•[HF.ŒŸ•i‹æ•ª,
    S_”„ã“`•[HF.“`•[‹æ•ª,
    S_”„ã“`•[HF.Žx•¥‹æ•ª,
    CASE WHEN M_Šé‹ÆŽd“üæ.“X•ÜŽd“ü’P‰¿Ý’è‹æ•ª = 1 THEN NULL ELSE CASE WHEN S_”„ã“`•[HF.“`•[‹æ•ª = 1 THEN S_”„ã“`•[HF.“X•Ü“`•[‡Œv‹àŠz * -1 ELSE S_”„ã“`•[HF.“X•Ü“`•[‡Œv‹àŠz END END AS “X•Ü“`•[‡Œv‹àŠz,
    CASE WHEN M_Šé‹ÆŽd“üæ.“X•ÜŽd“ü’P‰¿Ý’è‹æ•ª = 1 THEN NULL ELSE CASE WHEN S_”„ã“`•[HF.“`•[‹æ•ª = 1 THEN S_”„ã“`•[HF.“X•Ü“`•[ŠOÅ‘ÎÛ‹àŠz * -1 ELSE S_”„ã“`•[HF.“X•Ü“`•[ŠOÅ‘ÎÛ‹àŠz END END AS “X•Ü“`•[ŠOÅ‘ÎÛ‹àŠz,
    CASE WHEN M_Šé‹ÆŽd“üæ.“X•ÜŽd“ü’P‰¿Ý’è‹æ•ª = 1 THEN NULL ELSE CASE WHEN S_”„ã“`•[HF.“`•[‹æ•ª = 1 THEN S_”„ã“`•[HF.“X•Ü“`•[ŠOÅÁ”ïÅ‹àŠz * -1 ELSE S_”„ã“`•[HF.“X•Ü“`•[ŠOÅÁ”ïÅ‹àŠz END END AS “X•Ü“`•[ŠOÅÁ”ïÅ‹àŠz,
    CASE WHEN S_”„ã“`•[HF.“`•[‹æ•ª = 1 THEN S_”„ã“`•[HF.“`•[‡Œv‹àŠz * -1 ELSE S_”„ã“`•[HF.“`•[‡Œv‹àŠz END “`•[‡Œv‹àŠz,
    CASE WHEN S_”„ã“`•[HF.“`•[‹æ•ª = 1 THEN S_”„ã“`•[HF.“`•[ŠOÅ‘ÎÛ‹àŠz * -1 ELSE S_”„ã“`•[HF.“`•[ŠOÅ‘ÎÛ‹àŠz END “`•[ŠOÅ‘ÎÛ‹àŠz,
    CASE WHEN S_”„ã“`•[HF.“`•[‹æ•ª = 1 THEN S_”„ã“`•[HF.“`•[ŠOÅÁ”ïÅ‹àŠz * -1 ELSE S_”„ã“`•[HF.“`•[ŠOÅÁ”ïÅ‹àŠz END “`•[ŠOÅÁ”ïÅ‹àŠz,
    S_”„ã“`•[HF.Šm’è“úŽž,
    S_”„ã“`•[HF.“`•[”­s‹æ•ª,
    S_”„ã“`•[MF.s”Ô†,
    S_”„ã“`•[MF.Šé‹ÆHÞCD,
    S_”„ã“`•[MF.‹ÆŽÒHÞCD,
    M_‹ÆŽÒŠé‹ÆHÞ.‹ÆŽÒHÞ–¼Ì, 
    CASE WHEN S_”„ã“`•[HF.“`•[‹æ•ª = 1 THEN S_”„ã“`•[MF.”­’”—Ê * -1 ELSE S_”„ã“`•[MF.”­’”—Ê END ”­’”—Ê,
    CASE WHEN S_”„ã“`•[HF.“`•[‹æ•ª = 1 THEN S_”„ã“`•[MF.o‰×”—Ê * -1 ELSE S_”„ã“`•[MF.o‰×”—Ê END o‰×”—Ê,
    CASE WHEN S_”„ã“`•[HF.“`•[‹æ•ª = 1 THEN S_”„ã“`•[MF.”„ã”—Ê * -1 ELSE S_”„ã“`•[MF.”„ã”—Ê END ”„ã”—Ê,
    CASE WHEN M_Šé‹ÆŽd“üæ.“X•ÜŽd“ü’P‰¿Ý’è‹æ•ª = 1 THEN NULL ELSE S_”„ã“`•[MF.“X•Ü”„ã’P‰¿ END AS “X•Ü”„ã’P‰¿,
    CASE WHEN M_Šé‹ÆŽd“üæ.“X•ÜŽd“ü’P‰¿Ý’è‹æ•ª = 1 THEN NULL ELSE CASE WHEN S_”„ã“`•[HF.“`•[‹æ•ª = 1 THEN S_”„ã“`•[MF.“X•Ü”„ã‹àŠz * -1 ELSE S_”„ã“`•[MF.“X•Ü”„ã‹àŠz END END AS “X•Ü”„ã‹àŠz,
    S_”„ã“`•[MF.”„ã’P‰¿,
    CASE WHEN S_”„ã“`•[HF.“`•[‹æ•ª = 1 THEN S_”„ã“`•[MF.”„ã‹àŠz * -1 ELSE S_”„ã“`•[MF.”„ã‹àŠz END ”„ã‹àŠz, 
	S_Ä°Î°”­’“`•[•t‰Áî•ñHF.“`•[Ží•Ê,
	S_Ä°Î°”­’“`•[•t‰Áî•ñHF.”­’NO,
	S_Ä°Î°”­’“`•[•t‰Áî•ñHF.’¼‘—æ–¼Ì,
	S_Ä°Î°”­’“`•[•t‰Áî•ñHF.’¼‘—æ—X•Ö”Ô†,
	S_Ä°Î°”­’“`•[•t‰Áî•ñHF.’¼‘—æZŠ,
	S_Ä°Î°”­’“`•[•t‰Áî•ñHF.’¼‘—æ“d˜b”Ô†,
	S_Ä°Î°”­’“`•[•t‰Áî•ñHF.’¼‘—”õl,
	S_Ä°Î°”­’“`•[•t‰Áî•ñHF.’ ‡Žd“üæCD 
FROM (((((((S_”„ã“`•[HF LEFT JOIN S_”„ã“`•[MF
ON  S_”„ã“`•[HF.Šé‹ÆCD=S_”„ã“`•[MF.Šé‹ÆCD 
AND S_”„ã“`•[HF.Šé‹Æ“`•[”Ô†=S_”„ã“`•[MF.Šé‹Æ“`•[”Ô†)
LEFT JOIN M_“X•Ü ON S_”„ã“`•[HF.Šé‹ÆCD = M_“X•Ü.Šé‹ÆCD 
    AND   S_”„ã“`•[HF.“X•ÜCD = M_“X•Ü.“X•ÜCD)
LEFT JOIN M_•”–å ON S_”„ã“`•[HF.Šé‹ÆCD = M_•”–å.Šé‹ÆCD 
    AND   S_”„ã“`•[HF.“X•ÜCD = M_•”–å.“X•ÜCD
    AND   S_”„ã“`•[HF.•”–åCD = M_•”–å.•”–åCD)
LEFT JOIN M_Šé‹Æ ON S_”„ã“`•[HF.Šé‹ÆCD = M_Šé‹Æ.Šé‹ÆCD)
LEFT JOIN M_Žd“üæ‰c‹ÆŠ ON S_”„ã“`•[HF.Žd“üæCD = M_Žd“üæ‰c‹ÆŠ.Žd“üæCD 
    AND   S_”„ã“`•[HF.Žd“üæ‰c‹ÆŠCD = M_Žd“üæ‰c‹ÆŠ.‰c‹ÆŠCD)
LEFT JOIN M_‰È–Ú ON S_”„ã“`•[HF.Šé‹ÆCD = M_‰È–Ú.Šé‹ÆCD 
    AND   S_”„ã“`•[HF.‰È–ÚCD = M_‰È–Ú.‰È–ÚCD)
LEFT JOIN M_Šé‹ÆHÞ ON S_”„ã“`•[MF.Šé‹ÆCD= M_Šé‹ÆHÞ.Šé‹ÆCD 
    AND   S_”„ã“`•[MF.Šé‹ÆCD = M_Šé‹ÆHÞ.Šé‹ÆCD
    AND   S_”„ã“`•[MF.Šé‹ÆHÞCD = M_Šé‹ÆHÞ.Šé‹ÆHÞCD
LEFT JOIN M_HÞ“X•Ü’P‰¿ ON S_”„ã“`•[MF.Šé‹ÆCD = M_HÞ“X•Ü’P‰¿.Šé‹ÆCD
    AND   S_”„ã“`•[MF.Šé‹ÆHÞCD = M_HÞ“X•Ü’P‰¿.Šé‹ÆHÞCD
    AND   S_”„ã“`•[HF.“X•ÜCD = M_HÞ“X•Ü’P‰¿.“X•ÜCD
LEFT JOIN M_HÞ’n‹æ’P‰¿ ON S_”„ã“`•[MF.Šé‹ÆCD = M_HÞ’n‹æ’P‰¿.Šé‹ÆCD
    AND   S_”„ã“`•[MF.Šé‹ÆHÞCD = M_HÞ’n‹æ’P‰¿.Šé‹ÆHÞCD
    AND   M_“X•Ü.’n‹æCD = M_HÞ’n‹æ’P‰¿.’n‹æCD
LEFT JOIN M_‹ÆŽÒŠé‹ÆHÞ ON 
    CASE WHEN M_HÞ“X•Ü’P‰¿.VŽd“üæŠJŽn“ú IS NOT NULL THEN
        CASE WHEN S_”„ã“`•[HF.”„ã“ú <= M_HÞ“X•Ü’P‰¿.VŽd“üæŠJŽn“ú THEN
            M_HÞ“X•Ü’P‰¿.‹ŒHÞID ELSE M_HÞ“X•Ü’P‰¿.VHÞID END
    ELSE
        CASE WHEN M_HÞ’n‹æ’P‰¿.VŽd“üæŠJŽn“ú IS NOT NULL THEN
            CASE WHEN S_”„ã“`•[HF.”„ã“ú <= M_HÞ’n‹æ’P‰¿.VŽd“üæŠJŽn“ú THEN
                M_HÞ’n‹æ’P‰¿.‹ŒHÞID ELSE M_HÞ’n‹æ’P‰¿.VHÞID END
        ELSE
            CASE WHEN S_”„ã“`•[HF.”„ã“ú <= M_Šé‹ÆHÞ.VŽd“üæŠJŽn“ú THEN
                M_Šé‹ÆHÞ.‹ŒHÞID ELSE M_Šé‹ÆHÞ.VHÞID END END END = M_‹ÆŽÒŠé‹ÆHÞ.HÞID
    AND   S_”„ã“`•[HF.Žd“üæCD=M_‹ÆŽÒŠé‹ÆHÞ.‹ÆŽÒCD)
LEFT JOIN M_Šé‹ÆŽd“üæ ON S_”„ã“`•[HF.Šé‹ÆCD = M_Šé‹ÆŽd“üæ.Šé‹ÆCD
    AND   S_”„ã“`•[HF.Žd“üæCD = M_Šé‹ÆŽd“üæ.Žd“üæCD
LEFT JOIN M_Šé‹Æ WM_FCµ°Å°Šé‹Æ ON M_“X•Ü.FCµ°Å°Šé‹ÆCD = WM_FCµ°Å°Šé‹Æ.Šé‹ÆCD
LEFT JOIN S_Ä°Î°”­’“`•[•t‰Áî•ñHF ON S_Ä°Î°”­’“`•[•t‰Áî•ñHF.Šé‹ÆCD = S_”„ã“`•[HF.Šé‹ÆCD 
    AND S_Ä°Î°”­’“`•[•t‰Áî•ñHF.Šé‹Æ“`•[”Ô† = S_”„ã“`•[HF.Šé‹Æ“`•[”Ô†



GO
SET QUOTED_IDENTIFIER OFF
GO
SET ANSI_NULLS ON
GO

