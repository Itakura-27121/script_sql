if exists (select * from dbo.sysobjects where id = object_id(N'[PW_NECId“ü“`•[MFæ“¾]') and OBJECTPROPERTY(id, N'IsProcedure') = 1)
DROP PROCEDURE PW_NECId“ü“`•[MFæ“¾
GO

SET QUOTED_IDENTIFIER ON 
GO
SET ANSI_NULLS ON 
GO

CREATE PROCEDURE PW_NECId“ü“`•[MFæ“¾
     @intKigyoCd int          /* Šé‹ÆƒR[ƒh */
    ,@intTenpoCd int          /* “X•ÜƒR[ƒh */
	,@vcrKikanFr varchar(19)  /* ŠúŠÔFr */
	,@vcrKikanTo varchar(19)  /* ŠúŠÔTo */
    ,@intGetsujiKbn int       /* ŒŸ‹æ•ª */

AS
/*ÌÌÌÌÌÌÌÌÌÌÌÌÌÌÌÌÌÌÌÌÌÌÌÌÌÌÌÌÌÌÌÌÌÌ
//  ŠÖ”–¼@ : PW_NECId“ü“`•[MF
//  ”Å”@@ : 001
//  ‹@”\ŠT—v : NEC-Iƒf[ƒ^˜AŒg@M_d“üæ’Šo
//  ˆø”@@ : @intKigyoCd 		int          :Šé‹ÆCD
//  @@@@ : @intTenpoCd 		int          :“X•ÜCD
//  @@@@ : @vcrKikanFr  	varchar(19)  :ŠúŠÔFr
//  @@@@ : @vcrKikanTo 		varchar(90)  :ŠúŠÔTo
//  @@@@ : @intGetsujiKbn	int          :ŒŸ‹æ•ª
//  ”õl@@ :
//  XV—š—ğ : 2008/08/20 V‹Kì¬ by ‘å’ë
//ÌÌÌÌÌÌÌÌÌÌÌÌÌÌÌÌÌÌÌÌÌÌÌÌÌÌÌÌÌÌÌÌÌ*/

SET NoCount ON

DECLARE @vcrSQL				varchar(8000)	/* SQL */

/* SELECT•¶”­s */
SET @vcrSQL = '

 SELECT 
  S_d“ü“`•[MF.Šé‹ÆCD
 ,S_d“ü“`•[MF.Šé‹Æ“`•[”Ô†
 ,S_d“ü“`•[MF.s”Ô†
 ,S_d“ü“`•[MF.Šé‹ÆHŞCD
 ,S_d“ü“`•[MF.‹ÆÒHŞCD
 ,S_d“ü“`•[MF.”­’”—Ê
 ,S_d“ü“`•[MF.o‰×”—Ê
 ,S_d“ü“`•[MF.d“ü”—Ê
 ,S_d“ü“`•[MF.“X•Üd“ü’P‰¿
 ,S_d“ü“`•[MF.“X•Üd“ü‹àŠz
 ,S_d“ü“`•[MF.d“ü’P‰¿
 ,S_d“ü“`•[MF.d“ü‹àŠz
 ,S_d“ü“`•[MF.“E—vCD
 ,S_d“ü“`•[MF.“E—v•¶Œ¾
 ,''********'' as Õ°»ŞID
 ,S_d“ü“`•[MF.XV“ú•t
 FROM S_d“ü“`•[MF
 left join S_d“ü“`•[HF
   on  S_d“ü“`•[MF.Šé‹ÆCD=S_d“ü“`•[HF.Šé‹ÆCD
   and S_d“ü“`•[MF.Šé‹Æ“`•[”Ô†=S_d“ü“`•[HF.Šé‹Æ“`•[”Ô†
 where S_d“ü“`•[MF.Šé‹ÆCD=' + CONVERT(varchar,@intKigyoCd) + '
   and S_d“ü“`•[HF.“X•ÜCD=' + CONVERT(varchar,@intTenpoCd) 

if @intGetsujiKbn = 0 
	BEGIN
		SET @vcrSQL = @vcrSQL + ' and S_d“ü“`•[MF.XV“ú•t >= ''' + @vcrKikanFr + ''''
							  + ' and S_d“ü“`•[MF.XV“ú•t <  ''' + @vcrKikanTo + ''''
	END
ELSE
	BEGIN
		SET @vcrSQL = @vcrSQL + ' and S_d“ü“`•[HF.¸Zd“ü“ú >= ''' + @vcrKikanFr + ''''
							  + ' and S_d“ü“`•[HF.¸Zd“ü“ú <= ''' + @vcrKikanTo + ''''
	END


EXECUTE(@vcrSQL)

