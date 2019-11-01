SET QUOTED_IDENTIFIER ON 
GO
SET ANSI_NULLS ON 
GO

DROP  PROCEDURE PW_ŒŸíœ
GO

CREATE  PROCEDURE PW_ŒŸíœ
AS
/*
¡¡¡¡¡¡¡¡¡¡¡¡¡¡¡¡¡¡¡¡¡¡¡¡¡¡¡¡¡¡¡¡¡¡
¡	ŠÖ”–¼		:	PW_ŒŸíœ
¡	”Å”			:	001
¡	‹@”\ŠT—v	:	Šeƒtƒ@ƒCƒ‹‚ğíœ
¡	ˆø”			:	–³‚µ
¡	–ß‚è’l		:
¡	”õl			:
¡	XV—š—ğ	: 2001/04/12 	V‹Kì¬ by RŒû
¡¡¡¡¡¡¡¡¡¡¡¡¡¡¡¡¡¡¡¡¡¡¡¡¡¡¡¡¡¡¡¡¡¡
*/

SET NoCount ON

/*------------------*/
/*		’è		‹`			*/
/*------------------*/
--ƒRƒ“ƒgƒ[ƒ‹‚l‚©‚ç‚Ìæ“¾
DECLARE @numSiire	numeric(3,0)			--d“ü‚e•Û‘¶Œ”

DECLARE @agstrQuery		varchar(1000)	--SQL•¶š—ñ
DECLARE @varDelTime		varchar(10)		--íœ‘ÎÛ


/*------------------*/
/*       ˆ—      	*/
/*------------------*/

BEGIN TRANSACTION	/* ƒgƒ‰ƒ“ƒUƒNƒVƒ‡ƒ“ */
	-- M_ºİÄÛ°Ùæ“¾
	SELECT @numSiire = d“üF•Û‘¶Œ” FROM M_ºİÄÛ°Ù WHERE ID = 1

	SET @numSiire = @numSiire - 1

	SET @varDelTime=LEFT(REPLACE(CONVERT(varchar,DATEADD(MONTH,@numSiire*(-1),GETDATE()),120),'-','/'),8) + '99'

	-- d“ü“`•[MFƒoƒbƒNƒAƒbƒv
	SET @agstrQuery = 'INSERT INTO BK_d“ü“`•[MF SELECT S_d“ü“`•[MF.* '
	SET @agstrQuery = @agstrQuery + 'FROM S_d“ü“`•[HF INNER JOIN S_d“ü“`•[MF ON '
	SET @agstrQuery = @agstrQuery + 'S_d“ü“`•[HF.Šé‹ÆCD = S_d“ü“`•[MF.Šé‹ÆCD '
	SET @agstrQuery = @agstrQuery + 'AND S_d“ü“`•[HF.Šé‹Æ“`•[”Ô† = S_d“ü“`•[MF.Šé‹Æ“`•[”Ô† '
	SET @agstrQuery = @agstrQuery + 'WHERE S_d“ü“`•[HF.¸Zd“ü“ú <= ''' + @varDelTime + ''''

	PRINT @agstrQuery
	exec(@agstrQuery)
	IF @@error <> 0 GOTO Error_RollBack

	-- d“ü“`•[MFíœ
	SET @agstrQuery = 'DELETE S_d“ü“`•[MF '
	SET @agstrQuery = @agstrQuery + 'FROM S_d“ü“`•[HF INNER JOIN S_d“ü“`•[MF ON '
	SET @agstrQuery = @agstrQuery + 'S_d“ü“`•[HF.Šé‹ÆCD = S_d“ü“`•[MF.Šé‹ÆCD '
	SET @agstrQuery = @agstrQuery + 'AND S_d“ü“`•[HF.Šé‹Æ“`•[”Ô† = S_d“ü“`•[MF.Šé‹Æ“`•[”Ô† '
	SET @agstrQuery = @agstrQuery + 'WHERE S_d“ü“`•[HF.¸Zd“ü“ú <= ''' + @varDelTime + ''''
	PRINT @agstrQuery
	exec(@agstrQuery)
	IF @@error <> 0 GOTO Error_RollBack

	-- d“ü“`•[HFƒoƒbƒNƒAƒbƒv
	SET @agstrQuery = 'INSERT INTO BK_d“ü“`•[HF SELECT * FROM S_d“ü“`•[HF WHERE ¸Zd“ü“ú <= ''' + @varDelTime + ''''
	PRINT @agstrQuery
	exec(@agstrQuery)
	IF @@error <> 0 GOTO Error_RollBack

	-- d“ü“`•[HFíœ
	SET @agstrQuery = 'DELETE S_d“ü“`•[HF WHERE ¸Zd“ü“ú <= ''' + @varDelTime + ''''
	PRINT @agstrQuery
	exec(@agstrQuery)
	IF @@error <> 0 GOTO Error_RollBack

	-- x•¥“`•[MFƒoƒbƒNƒAƒbƒv
	SET @agstrQuery = 'INSERT INTO BK_x•¥“`•[MF SELECT K_x•¥“`•[MF.* '
	SET @agstrQuery = @agstrQuery + 'FROM K_x•¥“`•[HF INNER JOIN K_x•¥“`•[MF ON '
	SET @agstrQuery = @agstrQuery + 'K_x•¥“`•[HF.Šé‹ÆCD = K_x•¥“`•[MF.Šé‹ÆCD '
	SET @agstrQuery = @agstrQuery + 'AND K_x•¥“`•[HF.“`•[”Ô† = K_x•¥“`•[MF.“`•[”Ô† '
	SET @agstrQuery = @agstrQuery + 'WHERE K_x•¥“`•[HF.x•¥“ú <= ''' + @varDelTime + ''''
	PRINT @agstrQuery
	exec(@agstrQuery)
	IF @@error <> 0 GOTO Error_RollBack

	-- x•¥“`•[MFíœ
	SET @agstrQuery = 'DELETE K_x•¥“`•[MF '
	SET @agstrQuery = @agstrQuery + 'FROM K_x•¥“`•[HF INNER JOIN K_x•¥“`•[MF ON '
	SET @agstrQuery = @agstrQuery + 'K_x•¥“`•[HF.Šé‹ÆCD = K_x•¥“`•[MF.Šé‹ÆCD '
	SET @agstrQuery = @agstrQuery + 'AND K_x•¥“`•[HF.“`•[”Ô† = K_x•¥“`•[MF.“`•[”Ô† '
	SET @agstrQuery = @agstrQuery + 'WHERE K_x•¥“`•[HF.x•¥“ú <= ''' + @varDelTime + ''''
	exec(@agstrQuery)
	IF @@error <> 0 GOTO Error_RollBack

	-- x•¥“`•[HFƒoƒbƒNƒAƒbƒv
	SET @agstrQuery = 'INSERT INTO BK_x•¥“`•[HF SELECT * FROM K_x•¥“`•[HF WHERE x•¥“ú <= ''' + @varDelTime + ''''
	exec(@agstrQuery)
	IF @@error <> 0 GOTO Error_RollBack

	-- x•¥“`•[HFíœ
	SET @agstrQuery = 'DELETE K_x•¥“`•[HF WHERE x•¥“ú <= ''' + @varDelTime + ''''
	exec(@agstrQuery)
	IF @@error <> 0 GOTO Error_RollBack

	-- ”„ã“`•[MFƒoƒbƒNƒAƒbƒv
	SET @agstrQuery = 'INSERT INTO BK_”„ã“`•[MF SELECT S_”„ã“`•[MF.* '
	SET @agstrQuery = @agstrQuery + 'FROM S_”„ã“`•[HF INNER JOIN S_”„ã“`•[MF ON '
	SET @agstrQuery = @agstrQuery + 'S_”„ã“`•[HF.Šé‹ÆCD = S_”„ã“`•[MF.Šé‹ÆCD '
	SET @agstrQuery = @agstrQuery + 'AND S_”„ã“`•[HF.Šé‹Æ“`•[”Ô† = S_”„ã“`•[MF.Šé‹Æ“`•[”Ô† '
	SET @agstrQuery = @agstrQuery + 'WHERE S_”„ã“`•[HF.”„ã“ú <= ''' + @varDelTime + ''''
	exec(@agstrQuery)
	IF @@error <> 0 GOTO Error_RollBack

	-- ”„ã“`•[MFíœ
	SET @agstrQuery = 'DELETE S_”„ã“`•[MF '
	SET @agstrQuery = @agstrQuery + 'FROM S_”„ã“`•[HF INNER JOIN S_”„ã“`•[MF ON '
	SET @agstrQuery = @agstrQuery + 'S_”„ã“`•[HF.Šé‹ÆCD = S_”„ã“`•[MF.Šé‹ÆCD '
	SET @agstrQuery = @agstrQuery + 'AND S_”„ã“`•[HF.Šé‹Æ“`•[”Ô† = S_”„ã“`•[MF.Šé‹Æ“`•[”Ô† '
	SET @agstrQuery = @agstrQuery + 'WHERE S_”„ã“`•[HF.”„ã“ú <= ''' + @varDelTime + ''''
	exec(@agstrQuery)
	IF @@error <> 0 GOTO Error_RollBack

	-- ”„ã“`•[HFƒoƒbƒNƒAƒbƒv
	SET @agstrQuery = 'INSERT INTO BK_”„ã“`•[HF SELECT * FROM S_”„ã“`•[HF WHERE ”„ã“ú <= ''' + @varDelTime + ''''
	exec(@agstrQuery)
	IF @@error <> 0 GOTO Error_RollBack

	-- ”„ã“`•[HFíœ
	SET @agstrQuery = 'DELETE S_”„ã“`•[HF WHERE ”„ã“ú <= ''' + @varDelTime + ''''
	exec(@agstrQuery)
	IF @@error <> 0 GOTO Error_RollBack


COMMIT TRANSACTION		/* ƒRƒ~ƒbƒg */
RETURN 0

/* ƒGƒ‰[ˆ— */
Error_RollBack:
	ROLLBACK TRANSACTION	/* ƒ[ƒ‹ƒoƒbƒN */
	RETURN 1
GO
SET QUOTED_IDENTIFIER OFF 
GO
SET ANSI_NULLS ON 
GO

