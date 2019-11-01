if exists (select * from dbo.sysobjects where id = object_id(N'[dbo].[PS_W_DL_S_d“ü“`•[HFì¬1_”õl—L‚è]') and OBJECTPROPERTY(id, N'IsProcedure') = 1)
drop procedure [dbo].[PS_W_DL_S_d“ü“`•[HFì¬1_”õl—L‚è]
GO

SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO



CREATE  PROCEDURE PS_W_DL_S_d“ü“`•[HFì¬1_”õl—L‚è
	 @varSessionId				varchar(20)
	,@varCreateDate				varchar(19)
	,@varServerName				varchar(20)
	,@numPatternCode			numeric(5, 0)
	,@numKigyoCode				numeric(8, 0)
	,@numStartup				numeric(1, 0)
	,@varDateColName			varchar(50)
	,@varTargetDateF			varchar(10)
	,@varTargetDateT			varchar(10)
	,@varOutputBeginDate		varchar(10)
	,@varProcessStartDateTime	varchar(19)
	,@numChushutsuKubun			numeric(1, 0)
	,@numDenpyoKubun			numeric(1, 0)
	,@numExistsShiiresaki		numeric(1, 0)
	,@numExistsBumon			numeric(1, 0)
	,@numExistsKamoku			numeric(1, 0)
	,@numExistsDaiBunrui		numeric(1, 0)
	,@numExistsChuBunrui		numeric(1, 0)
	,@numShokuzaiCodeKubun		numeric(1, 0)
	,@varShokuzaiCodeFrom		varchar(13)
	,@varShokuzaiCodeTo			varchar(13)
	,@numExistsShokuzaiCode		numeric(1, 0)
	,@varShokuzaiName			varchar(50)
	,@varJishaKanriKoumoku		varchar(50)
	,@varJisshiDateF			varchar(10)
	,@varJisshiDateT			varchar(10)
	,@numTeikyoTimeCode			numeric(8, 0)
AS
BEGIN
/************************************************************************
 *  ƒIƒuƒWƒFƒNƒg: [PS_W_DL_S_d“ü“`•[HFì¬1_”õl—L‚è]
 *  ‹@”\ŠT—v    : S_d“ü“`•[HF‚Ìƒf[ƒ^‚ğW_DL_S_d“ü“`•[HF‚Ö“o˜^i”õl‚àİ’èj
 *  ˆø”        : @varSessionId				: SESSIONIDi‚Ü‚½‚ÍA"ƒvƒƒZƒXID_ƒXƒŒƒbƒhID"j
 *              : @varCreateDate			: ì¬“ú
 *              : @varServerName			: ƒT[ƒo[–¼
 *              : @numPatternCode			: ƒpƒ^[ƒ“CD
 *              : @numKigyoCode				: Šé‹ÆCD
 *              : @numStartup				: ‹N“®ƒ^ƒCƒvi1:d“üÀÑDL‰æ–Ê‹N“®j
 *              : @varDateColName			: ‘ÎÛŠúŠÔ€–Ú–¼
 *              : @varTargetDateF			: ‘ÎÛŠúŠÔFrom
 *              : @varTargetDateT			: ‘ÎÛŠúŠÔTo
 *              : @varOutputBeginDate		: o—Í‘ÎÛŠJn“ú
 *              : @varProcessStartDateTime	: ˆ—ŠJn“ú
 *              : @numChushutsuKubun		: ’Šo‹æ•ª
 *              : @numDenpyoKubun			: “`•[‹æ•ª
 *              : @numExistsShiiresaki		: ’ŠoğŒ‘I‘ğ—L–³id“üæj
 *              : @numExistsBumon			: ’ŠoğŒ‘I‘ğ—L–³i•”–åj
 *              : @numExistsKamoku			: ’ŠoğŒ‘I‘ğ—L–³i‰È–Új
 *              : @numExistsDaiBunrui		: ’ŠoğŒ‘I‘ğ—L–³i‘å•ª—Şj
 *              : @numExistsChuBunrui		: ’ŠoğŒ‘I‘ğ—L–³i’†•ª—Şj
 *              : @numShokuzaiCodeKubun		: HŞƒR[ƒh‹æ•ª
 *              : @varShokuzaiCodeFrom		: HŞƒR[ƒhFrom
 *              : @varShokuzaiCodeTo		: HŞƒR[ƒhTo
 *              : @numExistsShokuzaiCode	: ’ŠoğŒ‘I‘ğ—L–³iHŞCD(•¡”)j
 *              : @varShokuzaiName			: HŞ–¼Ì
 *              : @varJishaKanriKoumoku		: ©ĞŠÇ—€–Ú
 *              : @varJisshiDateF			: À{“úFrom
 *              : @varJisshiDateT			: À{“úTo
 *              : @numTeikyoTimeCode		: ’ñ‹ŸŠÔCD
 *  –ß‚è’l      : ˆ—ƒŒƒR[ƒh”
 *  ”õl        : 
 *  XV—š—ğ    : Rev 16.11.21  No.16_068 d“üÀÑDL‚Ì”õlo—Í uPS_W_DL_S_d“ü“`•[HFì¬1v‚ğŒ³‚ÉV‹Kì¬ by ”ª‘¾
 *              : Rev 17.1.16   d“üÀÑDL •Ô•i“`•[ƒ}ƒCƒiƒXŒvZ•s‹ï‡C³ by ––‰i
 *              : Rev 19.7.31   No.18_015 ŒyŒ¸Å—¦‘Î‰(s-57) - ‡Bó”­’Fo—Í‹@”\ by Îì
 ************************************************************************/
	
	-- –‘Oíœ
	DELETE FROM [W_DL_S_d“ü“`•[HF]
	WHERE [SESSIONID] = @varSessionId
	AND [ì¬“ú] = @varCreateDate
	AND [ƒT[ƒo[–¼] = @varServerName
	AND [ƒpƒ^[ƒ“CD] = @numPatternCode
	

	DECLARE @agstrQuery				NVARCHAR(MAX)	-- SQL•¶
	
	-- SQL\’z
	SET @agstrQuery = ''
	SET @agstrQuery = @agstrQuery + 'INSERT INTO [W_DL_S_d“ü“`•[HF]'
	SET @agstrQuery = @agstrQuery + '([SESSIONID]'
	SET @agstrQuery = @agstrQuery + ',[ì¬“ú]'
	SET @agstrQuery = @agstrQuery + ',[ƒT[ƒo[–¼]'
	SET @agstrQuery = @agstrQuery + ',[ƒpƒ^[ƒ“CD]'
	SET @agstrQuery = @agstrQuery + ',[Šé‹ÆCD]'
	SET @agstrQuery = @agstrQuery + ',[“X•ÜCD]'
	SET @agstrQuery = @agstrQuery + ',[•”–åCD]'
	SET @agstrQuery = @agstrQuery + ',[d“üæCD]'
	SET @agstrQuery = @agstrQuery + ',[d“üæ‰c‹ÆŠCD]'
	SET @agstrQuery = @agstrQuery + ',[‰È–ÚCD]'
	SET @agstrQuery = @agstrQuery + ',[Šé‹Æ“`•[”Ô†]'
	SET @agstrQuery = @agstrQuery + ',[Œ³Šé‹Æ“`•[”Ô†]'
	SET @agstrQuery = @agstrQuery + ',[“`•[‹æ•ª]'
	SET @agstrQuery = @agstrQuery + ',[x•¥‹æ•ª]'
	SET @agstrQuery = @agstrQuery + ',[”­’“ú]'
	SET @agstrQuery = @agstrQuery + ',[d“ü“ú]'
	SET @agstrQuery = @agstrQuery + ',[¸Zd“ü“ú]'
	SET @agstrQuery = @agstrQuery + ',[“X•Ü“`•[‡Œv‹àŠz]'
	SET @agstrQuery = @agstrQuery + ',[“X•Ü“`•[ŠOÅ‘ÎÛ‹àŠz]'
	SET @agstrQuery = @agstrQuery + ',[“X•Ü“`•[ŠOÅÁ”ïÅ‹àŠz]'
	SET @agstrQuery = @agstrQuery + ',[“`•[‡Œv‹àŠz]'
	SET @agstrQuery = @agstrQuery + ',[“`•[ŠOÅ‘ÎÛ‹àŠz]'
	SET @agstrQuery = @agstrQuery + ',[“`•[ŠOÅÁ”ïÅ‹àŠz]'
	SET @agstrQuery = @agstrQuery + ',[“`•[‹àŠz•„†]'
	SET @agstrQuery = @agstrQuery + ',[“X•Ü“`•[‡Œv‹àŠz_•„†–³]'
	SET @agstrQuery = @agstrQuery + ',[“X•Ü“`•[ŠOÅ‘ÎÛ‹àŠz_•„†–³]'
	SET @agstrQuery = @agstrQuery + ',[“X•Ü“`•[ŠOÅÁ”ïÅ‹àŠz_•„†–³]'
	SET @agstrQuery = @agstrQuery + ',[“`•[‡Œv‹àŠz_•„†–³]'
	SET @agstrQuery = @agstrQuery + ',[“`•[ŠOÅ‘ÎÛ‹àŠz_•„†–³]'
	SET @agstrQuery = @agstrQuery + ',[“`•[ŠOÅÁ”ïÅ‹àŠz_•„†–³]'
	SET @agstrQuery = @agstrQuery + ',[”õl]'
	SET @agstrQuery = @agstrQuery + ',[XV“ú•t]'
	SET @agstrQuery = @agstrQuery + ',[•Ô•iŒ³”NŒ]'
	SET @agstrQuery = @agstrQuery + ',[“X•Ü“`•[ŠOÅ‘ÎÛ‹àŠz_•W€Å—¦‘ÎÛ]'
	SET @agstrQuery = @agstrQuery + ',[“X•Ü“`•[ŠOÅ‘ÎÛ‹àŠz_ŒyŒ¸Å—¦‘ÎÛ]'
	SET @agstrQuery = @agstrQuery + ',[“X•Ü“`•[ŠOÅÁ”ïÅ‹àŠz_•W€Å—¦‘ÎÛ]'
	SET @agstrQuery = @agstrQuery + ',[“X•Ü“`•[ŠOÅÁ”ïÅ‹àŠz_ŒyŒ¸Å—¦‘ÎÛ]'
	SET @agstrQuery = @agstrQuery + ',[“X•Ü“`•[“àÅ‘ÎÛ‹àŠz]'
	SET @agstrQuery = @agstrQuery + ',[“X•Ü“`•[“àÅ‘ÎÛ‹àŠz_•W€Å—¦‘ÎÛ]'
	SET @agstrQuery = @agstrQuery + ',[“X•Ü“`•[“àÅ‘ÎÛ‹àŠz_ŒyŒ¸Å—¦‘ÎÛ]'
	SET @agstrQuery = @agstrQuery + ',[“X•Ü“`•[“àÅÁ”ïÅ‹àŠz]'
	SET @agstrQuery = @agstrQuery + ',[“X•Ü“`•[“àÅÁ”ïÅ‹àŠz_•W€Å—¦‘ÎÛ]'
	SET @agstrQuery = @agstrQuery + ',[“X•Ü“`•[“àÅÁ”ïÅ‹àŠz_ŒyŒ¸Å—¦‘ÎÛ]'
	SET @agstrQuery = @agstrQuery + ',[“X•Ü“`•[”ñ‰ÛÅ‘ÎÛ‹àŠz]'
	SET @agstrQuery = @agstrQuery + ',[“`•[ŠOÅ‘ÎÛ‹àŠz_•W€Å—¦‘ÎÛ]'
	SET @agstrQuery = @agstrQuery + ',[“`•[ŠOÅ‘ÎÛ‹àŠz_ŒyŒ¸Å—¦‘ÎÛ]'
	SET @agstrQuery = @agstrQuery + ',[“`•[ŠOÅÁ”ïÅ‹àŠz_•W€Å—¦‘ÎÛ]'
	SET @agstrQuery = @agstrQuery + ',[“`•[ŠOÅÁ”ïÅ‹àŠz_ŒyŒ¸Å—¦‘ÎÛ]'
	SET @agstrQuery = @agstrQuery + ',[“`•[“àÅ‘ÎÛ‹àŠz]'
	SET @agstrQuery = @agstrQuery + ',[“`•[“àÅ‘ÎÛ‹àŠz_•W€Å—¦‘ÎÛ]'
	SET @agstrQuery = @agstrQuery + ',[“`•[“àÅ‘ÎÛ‹àŠz_ŒyŒ¸Å—¦‘ÎÛ]'
	SET @agstrQuery = @agstrQuery + ',[“`•[“àÅÁ”ïÅ‹àŠz]'
	SET @agstrQuery = @agstrQuery + ',[“`•[“àÅÁ”ïÅ‹àŠz_•W€Å—¦‘ÎÛ]'
	SET @agstrQuery = @agstrQuery + ',[“`•[“àÅÁ”ïÅ‹àŠz_ŒyŒ¸Å—¦‘ÎÛ]'
	SET @agstrQuery = @agstrQuery + ',[“`•[”ñ‰ÛÅ‘ÎÛ‹àŠz]'
	SET @agstrQuery = @agstrQuery + ',[“`•[ŠOÅ‘ÎÛ‹àŠz•„†]'
	SET @agstrQuery = @agstrQuery + ',[“`•[ŠOÅ‘ÎÛ‹àŠz•„†_•W€Å—¦‘ÎÛ]'
	SET @agstrQuery = @agstrQuery + ',[“`•[ŠOÅ‘ÎÛ‹àŠz•„†_ŒyŒ¸Å—¦‘ÎÛ]'
	SET @agstrQuery = @agstrQuery + ',[“`•[“àÅ‘ÎÛ‹àŠz•„†]'
	SET @agstrQuery = @agstrQuery + ',[“`•[“àÅ‘ÎÛ‹àŠz•„†_•W€Å—¦‘ÎÛ]'
	SET @agstrQuery = @agstrQuery + ',[“`•[“àÅ‘ÎÛ‹àŠz•„†_ŒyŒ¸Å—¦‘ÎÛ]'
	SET @agstrQuery = @agstrQuery + ',[“`•[”ñ‰ÛÅ‘ÎÛ‹àŠz•„†]'
	SET @agstrQuery = @agstrQuery + ',[“X•Ü“`•[ŠOÅ‘ÎÛ‹àŠz_•W€Å—¦‘ÎÛ_•„†–³]'
	SET @agstrQuery = @agstrQuery + ',[“X•Ü“`•[ŠOÅ‘ÎÛ‹àŠz_ŒyŒ¸Å—¦‘ÎÛ_•„†–³]'
	SET @agstrQuery = @agstrQuery + ',[“X•Ü“`•[ŠOÅÁ”ïÅ‹àŠz_•W€Å—¦‘ÎÛ_•„†–³]'
	SET @agstrQuery = @agstrQuery + ',[“X•Ü“`•[ŠOÅÁ”ïÅ‹àŠz_ŒyŒ¸Å—¦‘ÎÛ_•„†–³]'
	SET @agstrQuery = @agstrQuery + ',[“X•Ü“`•[“àÅ‘ÎÛ‹àŠz_•„†–³]'
	SET @agstrQuery = @agstrQuery + ',[“X•Ü“`•[“àÅ‘ÎÛ‹àŠz_•W€Å—¦‘ÎÛ_•„†–³]'
	SET @agstrQuery = @agstrQuery + ',[“X•Ü“`•[“àÅ‘ÎÛ‹àŠz_ŒyŒ¸Å—¦‘ÎÛ_•„†–³]'
	SET @agstrQuery = @agstrQuery + ',[“X•Ü“`•[“àÅÁ”ïÅ‹àŠz_•„†–³]'
	SET @agstrQuery = @agstrQuery + ',[“X•Ü“`•[“àÅÁ”ïÅ‹àŠz_•W€Å—¦‘ÎÛ_•„†–³]'
	SET @agstrQuery = @agstrQuery + ',[“X•Ü“`•[“àÅÁ”ïÅ‹àŠz_ŒyŒ¸Å—¦‘ÎÛ_•„†–³]'
	SET @agstrQuery = @agstrQuery + ',[“X•Ü“`•[”ñ‰ÛÅ‘ÎÛ‹àŠz_•„†–³]'
	SET @agstrQuery = @agstrQuery + ',[“`•[ŠOÅ‘ÎÛ‹àŠz_•W€Å—¦‘ÎÛ_•„†–³]'
	SET @agstrQuery = @agstrQuery + ',[“`•[ŠOÅ‘ÎÛ‹àŠz_ŒyŒ¸Å—¦‘ÎÛ_•„†–³]'
	SET @agstrQuery = @agstrQuery + ',[“`•[ŠOÅÁ”ïÅ‹àŠz_•W€Å—¦‘ÎÛ_•„†–³]'
	SET @agstrQuery = @agstrQuery + ',[“`•[ŠOÅÁ”ïÅ‹àŠz_ŒyŒ¸Å—¦‘ÎÛ_•„†–³]'
	SET @agstrQuery = @agstrQuery + ',[“`•[“àÅ‘ÎÛ‹àŠz_•„†–³]'
	SET @agstrQuery = @agstrQuery + ',[“`•[“àÅ‘ÎÛ‹àŠz_•W€Å—¦‘ÎÛ_•„†–³]'
	SET @agstrQuery = @agstrQuery + ',[“`•[“àÅ‘ÎÛ‹àŠz_ŒyŒ¸Å—¦‘ÎÛ_•„†–³]'
	SET @agstrQuery = @agstrQuery + ',[“`•[“àÅÁ”ïÅ‹àŠz_•„†–³]'
	SET @agstrQuery = @agstrQuery + ',[“`•[“àÅÁ”ïÅ‹àŠz_•W€Å—¦‘ÎÛ_•„†–³]'
	SET @agstrQuery = @agstrQuery + ',[“`•[“àÅÁ”ïÅ‹àŠz_ŒyŒ¸Å—¦‘ÎÛ_•„†–³]'
	SET @agstrQuery = @agstrQuery + ',[“`•[”ñ‰ÛÅ‘ÎÛ‹àŠz_•„†–³]'

	SET @agstrQuery = @agstrQuery + ',[‹ŒÅ—¦Ì×¸Ş]'
	
	SET @agstrQuery = @agstrQuery + ',[“X•Ü“`•[Å‡Œv‹àŠz]'
	SET @agstrQuery = @agstrQuery + ',[“`•[Å‡Œv‹àŠz]'

	SET @agstrQuery = @agstrQuery + ',[“X•Ü“`•[Å‡Œv‹àŠz_•W€Å—¦‘ÎÛ]'
	SET @agstrQuery = @agstrQuery + ',[“X•Ü“`•[Å‡Œv‹àŠz_ŒyŒ¸Å—¦‘ÎÛ]'
	SET @agstrQuery = @agstrQuery + ',[“`•[Å‡Œv‹àŠz_•W€Å—¦‘ÎÛ]'
	SET @agstrQuery = @agstrQuery + ',[“`•[Å‡Œv‹àŠz_ŒyŒ¸Å—¦‘ÎÛ]'

	SET @agstrQuery = @agstrQuery + ',[“X•Ü“`•[Å‡Œv‹àŠz_•„†–³]'
	SET @agstrQuery = @agstrQuery + ',[“`•[Å‡Œv‹àŠz_•„†–³]'

	SET @agstrQuery = @agstrQuery + ',[“X•Ü“`•[Å‡Œv‹àŠz_•W€Å—¦‘ÎÛ_•„†–³]'
	SET @agstrQuery = @agstrQuery + ',[“X•Ü“`•[Å‡Œv‹àŠz_ŒyŒ¸Å—¦‘ÎÛ_•„†–³]'
	SET @agstrQuery = @agstrQuery + ',[“`•[Å‡Œv‹àŠz_•W€Å—¦‘ÎÛ_•„†–³]'
	SET @agstrQuery = @agstrQuery + ',[“`•[Å‡Œv‹àŠz_ŒyŒ¸Å—¦‘ÎÛ_•„†–³]'
	SET @agstrQuery = @agstrQuery + ') '
	SET @agstrQuery = @agstrQuery + 'SELECT'
	SET @agstrQuery = @agstrQuery + ' [W_DL_’Šo‘ÎÛŠé‹Æ“X•Ü].[SESSIONID]'
	SET @agstrQuery = @agstrQuery + ',[W_DL_’Šo‘ÎÛŠé‹Æ“X•Ü].[ì¬“ú]'
	SET @agstrQuery = @agstrQuery + ',[W_DL_’Šo‘ÎÛŠé‹Æ“X•Ü].[ƒT[ƒo[–¼]'
	SET @agstrQuery = @agstrQuery + ',[W_DL_’Šo‘ÎÛŠé‹Æ“X•Ü].[ƒpƒ^[ƒ“CD]'
	SET @agstrQuery = @agstrQuery + ',[S_d“ü“`•[HF].[Šé‹ÆCD]'
	SET @agstrQuery = @agstrQuery + ',[S_d“ü“`•[HF].[“X•ÜCD]'
	SET @agstrQuery = @agstrQuery + ',[S_d“ü“`•[HF].[•”–åCD]'
	SET @agstrQuery = @agstrQuery + ',[S_d“ü“`•[HF].[d“üæCD]'
	SET @agstrQuery = @agstrQuery + ',[S_d“ü“`•[HF].[d“üæ‰c‹ÆŠCD]'
	SET @agstrQuery = @agstrQuery + ',[S_d“ü“`•[HF].[‰È–ÚCD]'
	SET @agstrQuery = @agstrQuery + ',[S_d“ü“`•[HF].[Šé‹Æ“`•[”Ô†]'
	SET @agstrQuery = @agstrQuery + ',[S_d“ü“`•[HF].[Œ³Šé‹Æ“`•[”Ô†]'
	SET @agstrQuery = @agstrQuery + ',[S_d“ü“`•[HF].[“`•[‹æ•ª]'
	SET @agstrQuery = @agstrQuery + ',[S_d“ü“`•[HF].[x•¥‹æ•ª]'
	SET @agstrQuery = @agstrQuery + ',[S_d“ü“`•[HF].[”­’“ú]'
	SET @agstrQuery = @agstrQuery + ',[S_d“ü“`•[HF].[d“ü“ú]'
	SET @agstrQuery = @agstrQuery + ',[S_d“ü“`•[HF].[¸Zd“ü“ú]'
	SET @agstrQuery = @agstrQuery + ',CASE WHEN [S_d“ü“`•[HF].[“`•[‹æ•ª] = 1 THEN -[S_d“ü“`•[HF].[“X•Ü“`•[‡Œv‹àŠz]       ELSE [S_d“ü“`•[HF].[“X•Ü“`•[‡Œv‹àŠz]       END AS “X•Ü“`•[‡Œv‹àŠz'
	SET @agstrQuery = @agstrQuery + ',CASE WHEN [S_d“ü“`•[HF].[“`•[‹æ•ª] = 1 THEN -[S_d“ü“`•[HF].[“X•Ü“`•[ŠOÅ‘ÎÛ‹àŠz]   ELSE [S_d“ü“`•[HF].[“X•Ü“`•[ŠOÅ‘ÎÛ‹àŠz]   END AS “X•Ü“`•[ŠOÅ‘ÎÛ‹àŠz'
	SET @agstrQuery = @agstrQuery + ',CASE WHEN [S_d“ü“`•[HF].[“`•[‹æ•ª] = 1 THEN -[S_d“ü“`•[HF].[“X•Ü“`•[ŠOÅÁ”ïÅ‹àŠz] ELSE [S_d“ü“`•[HF].[“X•Ü“`•[ŠOÅÁ”ïÅ‹àŠz] END AS “X•Ü“`•[ŠOÅÁ”ïÅ‹àŠz'
	SET @agstrQuery = @agstrQuery + ',CASE WHEN [S_d“ü“`•[HF].[“`•[‹æ•ª] = 1 THEN -[S_d“ü“`•[HF].[“`•[‡Œv‹àŠz]           ELSE [S_d“ü“`•[HF].[“`•[‡Œv‹àŠz]           END AS “`•[‡Œv‹àŠz'
	SET @agstrQuery = @agstrQuery + ',CASE WHEN [S_d“ü“`•[HF].[“`•[‹æ•ª] = 1 THEN -[S_d“ü“`•[HF].[“`•[ŠOÅ‘ÎÛ‹àŠz]       ELSE [S_d“ü“`•[HF].[“`•[ŠOÅ‘ÎÛ‹àŠz]       END AS “`•[ŠOÅ‘ÎÛ‹àŠz'
	SET @agstrQuery = @agstrQuery + ',CASE WHEN [S_d“ü“`•[HF].[“`•[‹æ•ª] = 1 THEN -[S_d“ü“`•[HF].[“`•[ŠOÅÁ”ïÅ‹àŠz]     ELSE [S_d“ü“`•[HF].[“`•[ŠOÅÁ”ïÅ‹àŠz]     END AS “`•[ŠOÅÁ”ïÅ‹àŠz'
	SET @agstrQuery = @agstrQuery + ',CASE WHEN [S_d“ü“`•[HF].[“X•Ü“`•[‡Œv‹àŠz] >= 0'
	SET @agstrQuery = @agstrQuery + '      THEN CASE WHEN [S_d“ü“`•[HF].[“`•[‹æ•ª]=1 THEN ''-'' ELSE '' '' END'
	SET @agstrQuery = @agstrQuery + '      ELSE CASE WHEN [S_d“ü“`•[HF].[“`•[‹æ•ª]=1 THEN '' '' ELSE ''-'' END'
	SET @agstrQuery = @agstrQuery + '  END AS [“`•[‹àŠz•„†]'
	SET @agstrQuery = @agstrQuery + ',ABS([S_d“ü“`•[HF].[“X•Ü“`•[‡Œv‹àŠz]      ) AS [“X•Ü“`•[‡Œv‹àŠz_•„†–³]'
	SET @agstrQuery = @agstrQuery + ',ABS([S_d“ü“`•[HF].[“X•Ü“`•[ŠOÅ‘ÎÛ‹àŠz]  ) AS [“X•Ü“`•[ŠOÅ‘ÎÛ‹àŠz_•„†–³]'
	SET @agstrQuery = @agstrQuery + ',ABS([S_d“ü“`•[HF].[“X•Ü“`•[ŠOÅÁ”ïÅ‹àŠz]) AS [“X•Ü“`•[ŠOÅÁ”ïÅ‹àŠz_•„†–³]'
	SET @agstrQuery = @agstrQuery + ',ABS([S_d“ü“`•[HF].[“`•[‡Œv‹àŠz]          ) AS [“`•[‡Œv‹àŠz_•„†–³]'
	SET @agstrQuery = @agstrQuery + ',ABS([S_d“ü“`•[HF].[“`•[ŠOÅ‘ÎÛ‹àŠz]      ) AS [“`•[ŠOÅ‘ÎÛ‹àŠz_•„†–³]'
	SET @agstrQuery = @agstrQuery + ',ABS([S_d“ü“`•[HF].[“`•[ŠOÅÁ”ïÅ‹àŠz]    ) AS [“`•[ŠOÅÁ”ïÅ‹àŠz_•„†–³]'
	SET @agstrQuery = @agstrQuery + ',[S_d“ü“`•[HF].[”õl]'
	SET @agstrQuery = @agstrQuery + ',[S_d“ü“`•[HF].[XV“ú•t]'
	SET @agstrQuery = @agstrQuery + ',[S_d“ü“`•[HF].[•Ô•iŒ³”NŒ] AS [•Ô•iŒ³”NŒ]'
	SET @agstrQuery = @agstrQuery + ',(CASE WHEN [S_d“ü“`•[HF].[“`•[‹æ•ª] = 1 THEN -1 ELSE 1 END * [S_d“ü“`•[HF].[“X•Ü“`•[ŠOÅ‘ÎÛ‹àŠz_•W€Å—¦‘ÎÛ]     ) AS [“X•Ü“`•[ŠOÅ‘ÎÛ‹àŠz_•W€Å—¦‘ÎÛ]'
	SET @agstrQuery = @agstrQuery + ',(CASE WHEN [S_d“ü“`•[HF].[“`•[‹æ•ª] = 1 THEN -1 ELSE 1 END * [S_d“ü“`•[HF].[“X•Ü“`•[ŠOÅ‘ÎÛ‹àŠz_ŒyŒ¸Å—¦‘ÎÛ]     ) AS [“X•Ü“`•[ŠOÅ‘ÎÛ‹àŠz_ŒyŒ¸Å—¦‘ÎÛ] '
	SET @agstrQuery = @agstrQuery + ',(CASE WHEN [S_d“ü“`•[HF].[“`•[‹æ•ª] = 1 THEN -1 ELSE 1 END * [S_d“ü“`•[HF].[“X•Ü“`•[ŠOÅÁ”ïÅ‹àŠz_•W€Å—¦‘ÎÛ]   ) AS [“X•Ü“`•[ŠOÅÁ”ïÅ‹àŠz_•W€Å—¦‘ÎÛ]'
	SET @agstrQuery = @agstrQuery + ',(CASE WHEN [S_d“ü“`•[HF].[“`•[‹æ•ª] = 1 THEN -1 ELSE 1 END * [S_d“ü“`•[HF].[“X•Ü“`•[ŠOÅÁ”ïÅ‹àŠz_ŒyŒ¸Å—¦‘ÎÛ]   ) AS [“X•Ü“`•[ŠOÅÁ”ïÅ‹àŠz_ŒyŒ¸Å—¦‘ÎÛ]'
	SET @agstrQuery = @agstrQuery + ',(CASE WHEN [S_d“ü“`•[HF].[“`•[‹æ•ª] = 1 THEN -1 ELSE 1 END * [S_d“ü“`•[»ÌŞHF].[“X•Ü“`•[“àÅ‘ÎÛ‹àŠz]               ) AS [“X•Ü“`•[“àÅ‘ÎÛ‹àŠz]'
	SET @agstrQuery = @agstrQuery + ',(CASE WHEN [S_d“ü“`•[HF].[“`•[‹æ•ª] = 1 THEN -1 ELSE 1 END * [S_d“ü“`•[»ÌŞHF].[“X•Ü“`•[“àÅ‘ÎÛ‹àŠz_•W€Å—¦‘ÎÛ]  ) AS [“X•Ü“`•[“àÅ‘ÎÛ‹àŠz_•W€Å—¦‘ÎÛ] '
	SET @agstrQuery = @agstrQuery + ',(CASE WHEN [S_d“ü“`•[HF].[“`•[‹æ•ª] = 1 THEN -1 ELSE 1 END * [S_d“ü“`•[»ÌŞHF].[“X•Ü“`•[“àÅ‘ÎÛ‹àŠz_ŒyŒ¸Å—¦‘ÎÛ]  ) AS [“X•Ü“`•[“àÅ‘ÎÛ‹àŠz_ŒyŒ¸Å—¦‘ÎÛ] '
	SET @agstrQuery = @agstrQuery + ',(CASE WHEN [S_d“ü“`•[HF].[“`•[‹æ•ª] = 1 THEN -1 ELSE 1 END * [S_d“ü“`•[»ÌŞHF].[“X•Ü“`•[“àÅÁ”ïÅ‹àŠz]             ) AS [“X•Ü“`•[“àÅÁ”ïÅ‹àŠz] '
	SET @agstrQuery = @agstrQuery + ',(CASE WHEN [S_d“ü“`•[HF].[“`•[‹æ•ª] = 1 THEN -1 ELSE 1 END * [S_d“ü“`•[»ÌŞHF].[“X•Ü“`•[“àÅÁ”ïÅ‹àŠz_•W€Å—¦‘ÎÛ]) AS [“X•Ü“`•[“àÅÁ”ïÅ‹àŠz_•W€Å—¦‘ÎÛ]'
	SET @agstrQuery = @agstrQuery + ',(CASE WHEN [S_d“ü“`•[HF].[“`•[‹æ•ª] = 1 THEN -1 ELSE 1 END * [S_d“ü“`•[»ÌŞHF].[“X•Ü“`•[“àÅÁ”ïÅ‹àŠz_ŒyŒ¸Å—¦‘ÎÛ]) AS [“X•Ü“`•[“àÅÁ”ïÅ‹àŠz_ŒyŒ¸Å—¦‘ÎÛ]'
	SET @agstrQuery = @agstrQuery + ',(CASE WHEN [S_d“ü“`•[HF].[“`•[‹æ•ª] = 1 THEN -1 ELSE 1 END * [S_d“ü“`•[»ÌŞHF].[“X•Ü“`•[”ñ‰ÛÅ‘ÎÛ‹àŠz]             ) AS [“X•Ü“`•[”ñ‰ÛÅ‘ÎÛ‹àŠz]  '
	SET @agstrQuery = @agstrQuery + ',(CASE WHEN [S_d“ü“`•[HF].[“`•[‹æ•ª] = 1 THEN -1 ELSE 1 END * [S_d“ü“`•[HF].[“`•[ŠOÅ‘ÎÛ‹àŠz_•W€Å—¦‘ÎÛ]         ) AS [“`•[ŠOÅ‘ÎÛ‹àŠz_•W€Å—¦‘ÎÛ]  '
	SET @agstrQuery = @agstrQuery + ',(CASE WHEN [S_d“ü“`•[HF].[“`•[‹æ•ª] = 1 THEN -1 ELSE 1 END * [S_d“ü“`•[HF].[“`•[ŠOÅ‘ÎÛ‹àŠz_ŒyŒ¸Å—¦‘ÎÛ]         ) AS [“`•[ŠOÅ‘ÎÛ‹àŠz_ŒyŒ¸Å—¦‘ÎÛ]  '
	SET @agstrQuery = @agstrQuery + ',(CASE WHEN [S_d“ü“`•[HF].[“`•[‹æ•ª] = 1 THEN -1 ELSE 1 END * [S_d“ü“`•[HF].[“`•[ŠOÅÁ”ïÅ‹àŠz_•W€Å—¦‘ÎÛ]       ) AS [“`•[ŠOÅÁ”ïÅ‹àŠz_•W€Å—¦‘ÎÛ]'
	SET @agstrQuery = @agstrQuery + ',(CASE WHEN [S_d“ü“`•[HF].[“`•[‹æ•ª] = 1 THEN -1 ELSE 1 END * [S_d“ü“`•[HF].[“`•[ŠOÅÁ”ïÅ‹àŠz_ŒyŒ¸Å—¦‘ÎÛ]       ) AS [“`•[ŠOÅÁ”ïÅ‹àŠz_ŒyŒ¸Å—¦‘ÎÛ]'
	SET @agstrQuery = @agstrQuery + ',(CASE WHEN [S_d“ü“`•[HF].[“`•[‹æ•ª] = 1 THEN -1 ELSE 1 END * [S_d“ü“`•[»ÌŞHF].[“`•[“àÅ‘ÎÛ‹àŠz]                   ) AS [“`•[“àÅ‘ÎÛ‹àŠz] '
	SET @agstrQuery = @agstrQuery + ',(CASE WHEN [S_d“ü“`•[HF].[“`•[‹æ•ª] = 1 THEN -1 ELSE 1 END * [S_d“ü“`•[»ÌŞHF].[“`•[“àÅ‘ÎÛ‹àŠz_•W€Å—¦‘ÎÛ]      ) AS [“`•[“àÅ‘ÎÛ‹àŠz_•W€Å—¦‘ÎÛ] '
	SET @agstrQuery = @agstrQuery + ',(CASE WHEN [S_d“ü“`•[HF].[“`•[‹æ•ª] = 1 THEN -1 ELSE 1 END * [S_d“ü“`•[»ÌŞHF].[“`•[“àÅ‘ÎÛ‹àŠz_ŒyŒ¸Å—¦‘ÎÛ]      ) AS [“`•[“àÅ‘ÎÛ‹àŠz_ŒyŒ¸Å—¦‘ÎÛ] '
	SET @agstrQuery = @agstrQuery + ',(CASE WHEN [S_d“ü“`•[HF].[“`•[‹æ•ª] = 1 THEN -1 ELSE 1 END * [S_d“ü“`•[»ÌŞHF].[“`•[“àÅÁ”ïÅ‹àŠz]                 ) AS [“`•[“àÅÁ”ïÅ‹àŠz] '
	SET @agstrQuery = @agstrQuery + ',(CASE WHEN [S_d“ü“`•[HF].[“`•[‹æ•ª] = 1 THEN -1 ELSE 1 END * [S_d“ü“`•[»ÌŞHF].[“`•[“àÅÁ”ïÅ‹àŠz_•W€Å—¦‘ÎÛ]    ) AS [“`•[“àÅÁ”ïÅ‹àŠz_•W€Å—¦‘ÎÛ] '
	SET @agstrQuery = @agstrQuery + ',(CASE WHEN [S_d“ü“`•[HF].[“`•[‹æ•ª] = 1 THEN -1 ELSE 1 END * [S_d“ü“`•[»ÌŞHF].[“`•[“àÅÁ”ïÅ‹àŠz_ŒyŒ¸Å—¦‘ÎÛ]    ) AS [“`•[“àÅÁ”ïÅ‹àŠz_ŒyŒ¸Å—¦‘ÎÛ] '
	SET @agstrQuery = @agstrQuery + ',(CASE WHEN [S_d“ü“`•[HF].[“`•[‹æ•ª] = 1 THEN -1 ELSE 1 END * [S_d“ü“`•[»ÌŞHF].[“`•[”ñ‰ÛÅ‘ÎÛ‹àŠz]                 ) AS [“`•[”ñ‰ÛÅ‘ÎÛ‹àŠz] '

	SET @agstrQuery = @agstrQuery + ',CASE WHEN [S_d“ü“`•[HF].“`•[ŠOÅ‘ÎÛ‹àŠz >= 0'
	SET @agstrQuery = @agstrQuery + '      THEN CASE WHEN [S_d“ü“`•[HF].[“`•[‹æ•ª]=1 THEN ''-'' ELSE '' '' END'
	SET @agstrQuery = @agstrQuery + '      ELSE CASE WHEN [S_d“ü“`•[HF].[“`•[‹æ•ª]=1 THEN '' '' ELSE ''-'' END'
	SET @agstrQuery = @agstrQuery + '  END AS [“`•[ŠOÅ‘ÎÛ‹àŠz•„†]'
	SET @agstrQuery = @agstrQuery + ',CASE WHEN [S_d“ü“`•[HF].“`•[ŠOÅ‘ÎÛ‹àŠz_•W€Å—¦‘ÎÛ >= 0'
	SET @agstrQuery = @agstrQuery + '      THEN CASE WHEN [S_d“ü“`•[HF].[“`•[‹æ•ª]=1 THEN ''-'' ELSE '' '' END'
	SET @agstrQuery = @agstrQuery + '      ELSE CASE WHEN [S_d“ü“`•[HF].[“`•[‹æ•ª]=1 THEN '' '' ELSE ''-'' END'
	SET @agstrQuery = @agstrQuery + '  END AS [“`•[ŠOÅ‘ÎÛ‹àŠz•„†_•W€Å—¦‘ÎÛ]'
	SET @agstrQuery = @agstrQuery + ',CASE WHEN [S_d“ü“`•[HF].“`•[ŠOÅ‘ÎÛ‹àŠz_ŒyŒ¸Å—¦‘ÎÛ >= 0'
	SET @agstrQuery = @agstrQuery + '      THEN CASE WHEN [S_d“ü“`•[HF].[“`•[‹æ•ª]=1 THEN ''-'' ELSE '' '' END'
	SET @agstrQuery = @agstrQuery + '      ELSE CASE WHEN [S_d“ü“`•[HF].[“`•[‹æ•ª]=1 THEN '' '' ELSE ''-'' END'
	SET @agstrQuery = @agstrQuery + '  END AS [“`•[ŠOÅ‘ÎÛ‹àŠz•„†_ŒyŒ¸Å—¦‘ÎÛ]'
	SET @agstrQuery = @agstrQuery + ',CASE WHEN [S_d“ü“`•[»ÌŞHF].“`•[“àÅ‘ÎÛ‹àŠz >= 0'
	SET @agstrQuery = @agstrQuery + '      THEN CASE WHEN [S_d“ü“`•[HF].[“`•[‹æ•ª]=1 THEN ''-'' ELSE '' '' END'
	SET @agstrQuery = @agstrQuery + '      ELSE CASE WHEN [S_d“ü“`•[HF].[“`•[‹æ•ª]=1 THEN '' '' ELSE ''-'' END'
	SET @agstrQuery = @agstrQuery + '  END AS [“`•[“àÅ‘ÎÛ‹àŠz•„†]'
	SET @agstrQuery = @agstrQuery + ',CASE WHEN [S_d“ü“`•[»ÌŞHF].“`•[“àÅ‘ÎÛ‹àŠz_•W€Å—¦‘ÎÛ >= 0'
	SET @agstrQuery = @agstrQuery + '      THEN CASE WHEN [S_d“ü“`•[HF].[“`•[‹æ•ª]=1 THEN ''-'' ELSE '' '' END'
	SET @agstrQuery = @agstrQuery + '      ELSE CASE WHEN [S_d“ü“`•[HF].[“`•[‹æ•ª]=1 THEN '' '' ELSE ''-'' END'
	SET @agstrQuery = @agstrQuery + '  END AS [“`•[“àÅ‘ÎÛ‹àŠz•„†_•W€Å—¦‘ÎÛ]'
	SET @agstrQuery = @agstrQuery + ',CASE WHEN [S_d“ü“`•[»ÌŞHF].“`•[“àÅ‘ÎÛ‹àŠz_ŒyŒ¸Å—¦‘ÎÛ >= 0'
	SET @agstrQuery = @agstrQuery + '      THEN CASE WHEN [S_d“ü“`•[HF].[“`•[‹æ•ª]=1 THEN ''-'' ELSE '' '' END'
	SET @agstrQuery = @agstrQuery + '      ELSE CASE WHEN [S_d“ü“`•[HF].[“`•[‹æ•ª]=1 THEN '' '' ELSE ''-'' END'
	SET @agstrQuery = @agstrQuery + '  END AS [“`•[“àÅ‘ÎÛ‹àŠz•„†_ŒyŒ¸Å—¦‘ÎÛ]'
	SET @agstrQuery = @agstrQuery + ',CASE WHEN [S_d“ü“`•[»ÌŞHF].“`•[”ñ‰ÛÅ‘ÎÛ‹àŠz >= 0'
	SET @agstrQuery = @agstrQuery + '      THEN CASE WHEN [S_d“ü“`•[HF].[“`•[‹æ•ª]=1 THEN ''-'' ELSE '' '' END'
	SET @agstrQuery = @agstrQuery + '      ELSE CASE WHEN [S_d“ü“`•[HF].[“`•[‹æ•ª]=1 THEN '' '' ELSE ''-'' END'
	SET @agstrQuery = @agstrQuery + '  END AS [“`•[”ñ‰ÛÅ‘ÎÛ‹àŠz•„†]'

	SET @agstrQuery = @agstrQuery + ',ABS([S_d“ü“`•[HF].[“X•Ü“`•[ŠOÅ‘ÎÛ‹àŠz_•W€Å—¦‘ÎÛ]     ) AS [“X•Ü“`•[ŠOÅ‘ÎÛ‹àŠz_•W€Å—¦‘ÎÛ_•„†–³]'
	SET @agstrQuery = @agstrQuery + ',ABS([S_d“ü“`•[HF].[“X•Ü“`•[ŠOÅ‘ÎÛ‹àŠz_ŒyŒ¸Å—¦‘ÎÛ]     ) AS [“X•Ü“`•[ŠOÅ‘ÎÛ‹àŠz_ŒyŒ¸Å—¦‘ÎÛ_•„†–³]'
	SET @agstrQuery = @agstrQuery + ',ABS([S_d“ü“`•[HF].[“X•Ü“`•[ŠOÅÁ”ïÅ‹àŠz_•W€Å—¦‘ÎÛ]   ) AS [“X•Ü“`•[ŠOÅÁ”ïÅ‹àŠz_•W€Å—¦‘ÎÛ_•„†–³]'
	SET @agstrQuery = @agstrQuery + ',ABS([S_d“ü“`•[HF].[“X•Ü“`•[ŠOÅÁ”ïÅ‹àŠz_ŒyŒ¸Å—¦‘ÎÛ]   ) AS [“X•Ü“`•[ŠOÅÁ”ïÅ‹àŠz_ŒyŒ¸Å—¦‘ÎÛ_•„†–³]'
	SET @agstrQuery = @agstrQuery + ',ABS([S_d“ü“`•[»ÌŞHF].[“X•Ü“`•[“àÅ‘ÎÛ‹àŠz]               ) AS [“X•Ü“`•[“àÅ‘ÎÛ‹àŠz_•„†–³]'
	SET @agstrQuery = @agstrQuery + ',ABS([S_d“ü“`•[»ÌŞHF].[“X•Ü“`•[“àÅ‘ÎÛ‹àŠz_•W€Å—¦‘ÎÛ]  ) AS [“X•Ü“`•[“àÅ‘ÎÛ‹àŠz_•W€Å—¦‘ÎÛ_•„†–³]'
	SET @agstrQuery = @agstrQuery + ',ABS([S_d“ü“`•[»ÌŞHF].[“X•Ü“`•[“àÅ‘ÎÛ‹àŠz_ŒyŒ¸Å—¦‘ÎÛ]  ) AS [“X•Ü“`•[“àÅ‘ÎÛ‹àŠz_ŒyŒ¸Å—¦‘ÎÛ_•„†–³]'
	SET @agstrQuery = @agstrQuery + ',ABS([S_d“ü“`•[»ÌŞHF].[“X•Ü“`•[“àÅÁ”ïÅ‹àŠz]             ) AS [“X•Ü“`•[“àÅÁ”ïÅ‹àŠz_•„†–³]'
	SET @agstrQuery = @agstrQuery + ',ABS([S_d“ü“`•[»ÌŞHF].[“X•Ü“`•[“àÅÁ”ïÅ‹àŠz_•W€Å—¦‘ÎÛ]) AS [“X•Ü“`•[“àÅÁ”ïÅ‹àŠz_•W€Å—¦‘ÎÛ_•„†–³]'
	SET @agstrQuery = @agstrQuery + ',ABS([S_d“ü“`•[»ÌŞHF].[“X•Ü“`•[“àÅÁ”ïÅ‹àŠz_ŒyŒ¸Å—¦‘ÎÛ]) AS [“X•Ü“`•[“àÅÁ”ïÅ‹àŠz_ŒyŒ¸Å—¦‘ÎÛ_•„†–³]'
	SET @agstrQuery = @agstrQuery + ',ABS([S_d“ü“`•[»ÌŞHF].[“X•Ü“`•[”ñ‰ÛÅ‘ÎÛ‹àŠz]             ) AS [“X•Ü“`•[”ñ‰ÛÅ‘ÎÛ‹àŠz_•„†–³]'
	SET @agstrQuery = @agstrQuery + ',ABS([S_d“ü“`•[HF].[“`•[ŠOÅ‘ÎÛ‹àŠz_•W€Å—¦‘ÎÛ]         ) AS [“`•[ŠOÅ‘ÎÛ‹àŠz_•W€Å—¦‘ÎÛ_•„†–³]'
	SET @agstrQuery = @agstrQuery + ',ABS([S_d“ü“`•[HF].[“`•[ŠOÅ‘ÎÛ‹àŠz_ŒyŒ¸Å—¦‘ÎÛ]         ) AS [“`•[ŠOÅ‘ÎÛ‹àŠz_ŒyŒ¸Å—¦‘ÎÛ_•„†–³]'
	SET @agstrQuery = @agstrQuery + ',ABS([S_d“ü“`•[HF].[“`•[ŠOÅÁ”ïÅ‹àŠz_•W€Å—¦‘ÎÛ]       ) AS [“`•[ŠOÅÁ”ïÅ‹àŠz_•W€Å—¦‘ÎÛ_•„†–³]'
	SET @agstrQuery = @agstrQuery + ',ABS([S_d“ü“`•[HF].[“`•[ŠOÅÁ”ïÅ‹àŠz_ŒyŒ¸Å—¦‘ÎÛ]       ) AS [“`•[ŠOÅÁ”ïÅ‹àŠz_ŒyŒ¸Å—¦‘ÎÛ_•„†–³]'
	SET @agstrQuery = @agstrQuery + ',ABS([S_d“ü“`•[»ÌŞHF].[“`•[“àÅ‘ÎÛ‹àŠz]                   ) AS [“`•[“àÅ‘ÎÛ‹àŠz_•„†–³]'
	SET @agstrQuery = @agstrQuery + ',ABS([S_d“ü“`•[»ÌŞHF].[“`•[“àÅ‘ÎÛ‹àŠz_•W€Å—¦‘ÎÛ]      ) AS [“`•[“àÅ‘ÎÛ‹àŠz_•W€Å—¦‘ÎÛ_•„†–³]'
	SET @agstrQuery = @agstrQuery + ',ABS([S_d“ü“`•[»ÌŞHF].[“`•[“àÅ‘ÎÛ‹àŠz_ŒyŒ¸Å—¦‘ÎÛ]      ) AS [“`•[“àÅ‘ÎÛ‹àŠz_ŒyŒ¸Å—¦‘ÎÛ_•„†–³]'
	SET @agstrQuery = @agstrQuery + ',ABS([S_d“ü“`•[»ÌŞHF].[“`•[“àÅÁ”ïÅ‹àŠz]                 ) AS [“`•[“àÅÁ”ïÅ‹àŠz_•„†–³]'
	SET @agstrQuery = @agstrQuery + ',ABS([S_d“ü“`•[»ÌŞHF].[“`•[“àÅÁ”ïÅ‹àŠz_•W€Å—¦‘ÎÛ]    ) AS [“`•[“àÅÁ”ïÅ‹àŠz_•W€Å—¦‘ÎÛ_•„†–³]'
	SET @agstrQuery = @agstrQuery + ',ABS([S_d“ü“`•[»ÌŞHF].[“`•[“àÅÁ”ïÅ‹àŠz_ŒyŒ¸Å—¦‘ÎÛ]    ) AS [“`•[“àÅÁ”ïÅ‹àŠz_ŒyŒ¸Å—¦‘ÎÛ_•„†–³]'
	SET @agstrQuery = @agstrQuery + ',ABS([S_d“ü“`•[»ÌŞHF].[“`•[”ñ‰ÛÅ‘ÎÛ‹àŠz]                 ) AS [“`•[”ñ‰ÛÅ‘ÎÛ‹àŠz_•„†–³]'

	SET @agstrQuery = @agstrQuery + ',[S_d“ü“`•[HF].[‹ŒÅ—¦Ì×¸Ş]'

	SET @agstrQuery = @agstrQuery + ',CASE WHEN [S_d“ü“`•[HF].[“`•[‹æ•ª] = 1 THEN -1 ELSE 1 END * ([S_d“ü“`•[HF].[“X•Ü“`•[‡Œv‹àŠz] + [S_d“ü“`•[HF].[“X•Ü“`•[ŠOÅÁ”ïÅ‹àŠz]) AS [“X•Ü“`•[Å‡Œv‹àŠz]'
	SET @agstrQuery = @agstrQuery + ',CASE WHEN [S_d“ü“`•[HF].[“`•[‹æ•ª] = 1 THEN -1 ELSE 1 END * ([S_d“ü“`•[HF].[“`•[‡Œv‹àŠz]     + [S_d“ü“`•[HF].[“`•[ŠOÅÁ”ïÅ‹àŠz]    ) AS [“`•[Å‡Œv‹àŠz]'

	SET @agstrQuery = @agstrQuery + ',CASE WHEN [S_d“ü“`•[HF].[“`•[‹æ•ª] = 1 THEN -1 ELSE 1 END * ([S_d“ü“`•[HF].[“X•Ü“`•[ŠOÅ‘ÎÛ‹àŠz_•W€Å—¦‘ÎÛ] + [S_d“ü“`•[»ÌŞHF].[“X•Ü“`•[“àÅ‘ÎÛ‹àŠz_•W€Å—¦‘ÎÛ] + [S_d“ü“`•[HF].[“X•Ü“`•[ŠOÅÁ”ïÅ‹àŠz_•W€Å—¦‘ÎÛ]) AS [“X•Ü“`•[Å‡Œv‹àŠz_•W€Å—¦‘ÎÛ]'
	SET @agstrQuery = @agstrQuery + ',CASE WHEN [S_d“ü“`•[HF].[“`•[‹æ•ª] = 1 THEN -1 ELSE 1 END * ([S_d“ü“`•[HF].[“X•Ü“`•[ŠOÅ‘ÎÛ‹àŠz_ŒyŒ¸Å—¦‘ÎÛ] + [S_d“ü“`•[»ÌŞHF].[“X•Ü“`•[“àÅ‘ÎÛ‹àŠz_ŒyŒ¸Å—¦‘ÎÛ] + [S_d“ü“`•[HF].[“X•Ü“`•[ŠOÅÁ”ïÅ‹àŠz_ŒyŒ¸Å—¦‘ÎÛ]) AS [“X•Ü“`•[Å‡Œv‹àŠz_ŒyŒ¸Å—¦‘ÎÛ]'
	SET @agstrQuery = @agstrQuery + ',CASE WHEN [S_d“ü“`•[HF].[“`•[‹æ•ª] = 1 THEN -1 ELSE 1 END * ([S_d“ü“`•[HF].[“`•[ŠOÅ‘ÎÛ‹àŠz_•W€Å—¦‘ÎÛ]     + [S_d“ü“`•[»ÌŞHF].[“`•[“àÅ‘ÎÛ‹àŠz_•W€Å—¦‘ÎÛ]     + [S_d“ü“`•[HF].[“`•[ŠOÅÁ”ïÅ‹àŠz_•W€Å—¦‘ÎÛ]    ) AS [“`•[Å‡Œv‹àŠz_•W€Å—¦‘ÎÛ]'
	SET @agstrQuery = @agstrQuery + ',CASE WHEN [S_d“ü“`•[HF].[“`•[‹æ•ª] = 1 THEN -1 ELSE 1 END * ([S_d“ü“`•[HF].[“`•[ŠOÅ‘ÎÛ‹àŠz_ŒyŒ¸Å—¦‘ÎÛ]     + [S_d“ü“`•[»ÌŞHF].[“`•[“àÅ‘ÎÛ‹àŠz_ŒyŒ¸Å—¦‘ÎÛ]     + [S_d“ü“`•[HF].[“`•[ŠOÅÁ”ïÅ‹àŠz_ŒyŒ¸Å—¦‘ÎÛ]    ) AS [“`•[Å‡Œv‹àŠz_ŒyŒ¸Å—¦‘ÎÛ]'

	SET @agstrQuery = @agstrQuery + ',ABS(ISNULL([S_d“ü“`•[HF].[“X•Ü“`•[‡Œv‹àŠz],0) + ISNULL([S_d“ü“`•[HF].[“X•Ü“`•[ŠOÅÁ”ïÅ‹àŠz],0)) AS [“X•Ü“`•[Å‡Œv‹àŠz_•„†–³]'
	SET @agstrQuery = @agstrQuery + ',ABS(ISNULL([S_d“ü“`•[HF].[“`•[‡Œv‹àŠz]    ,0) + ISNULL([S_d“ü“`•[HF].[“`•[ŠOÅÁ”ïÅ‹àŠz]    ,0)) AS [“`•[Å‡Œv‹àŠz_•„†–³]'
	
	SET @agstrQuery = @agstrQuery + ',ABS(ISNULL([S_d“ü“`•[HF].[“X•Ü“`•[ŠOÅ‘ÎÛ‹àŠz_•W€Å—¦‘ÎÛ],0) + ISNULL([S_d“ü“`•[»ÌŞHF].[“X•Ü“`•[“àÅ‘ÎÛ‹àŠz_•W€Å—¦‘ÎÛ],0) + ISNULL([S_d“ü“`•[HF].[“X•Ü“`•[ŠOÅÁ”ïÅ‹àŠz_•W€Å—¦‘ÎÛ],0)) AS [“X•Ü“`•[Å‡Œv‹àŠz_•W€Å—¦‘ÎÛ_•„†–³]'
	SET @agstrQuery = @agstrQuery + ',ABS(ISNULL([S_d“ü“`•[HF].[“X•Ü“`•[ŠOÅ‘ÎÛ‹àŠz_ŒyŒ¸Å—¦‘ÎÛ],0) + ISNULL([S_d“ü“`•[»ÌŞHF].[“X•Ü“`•[“àÅ‘ÎÛ‹àŠz_ŒyŒ¸Å—¦‘ÎÛ],0) + ISNULL([S_d“ü“`•[HF].[“X•Ü“`•[ŠOÅÁ”ïÅ‹àŠz_ŒyŒ¸Å—¦‘ÎÛ],0)) AS [“X•Ü“`•[Å‡Œv‹àŠz_ŒyŒ¸Å—¦‘ÎÛ_•„†–³]'
	SET @agstrQuery = @agstrQuery + ',ABS(ISNULL([S_d“ü“`•[HF].[“`•[ŠOÅ‘ÎÛ‹àŠz_•W€Å—¦‘ÎÛ]    ,0) + ISNULL([S_d“ü“`•[»ÌŞHF].[“`•[“àÅ‘ÎÛ‹àŠz_•W€Å—¦‘ÎÛ]    ,0) + ISNULL([S_d“ü“`•[HF].[“`•[ŠOÅÁ”ïÅ‹àŠz_•W€Å—¦‘ÎÛ]    ,0)) AS [“`•[Å‡Œv‹àŠz_•W€Å—¦‘ÎÛ_•„†–³]'
	SET @agstrQuery = @agstrQuery + ',ABS(ISNULL([S_d“ü“`•[HF].[“`•[ŠOÅ‘ÎÛ‹àŠz_ŒyŒ¸Å—¦‘ÎÛ]    ,0) + ISNULL([S_d“ü“`•[»ÌŞHF].[“`•[“àÅ‘ÎÛ‹àŠz_ŒyŒ¸Å—¦‘ÎÛ]    ,0) + ISNULL([S_d“ü“`•[HF].[“`•[ŠOÅÁ”ïÅ‹àŠz_ŒyŒ¸Å—¦‘ÎÛ]    ,0)) AS [“`•[Å‡Œv‹àŠz_ŒyŒ¸Å—¦‘ÎÛ_•„†–³]'

	SET @agstrQuery = @agstrQuery + ' FROM [S_d“ü“`•[HF] WITH(NOLOCK)'
	SET @agstrQuery = @agstrQuery + ' INNER JOIN [W_DL_’Šo‘ÎÛŠé‹Æ“X•Ü] WITH(NOLOCK)'
	SET @agstrQuery = @agstrQuery + ' ON [W_DL_’Šo‘ÎÛŠé‹Æ“X•Ü].[Šé‹ÆCD] = [S_d“ü“`•[HF].[Šé‹ÆCD]'
	SET @agstrQuery = @agstrQuery + ' AND [W_DL_’Šo‘ÎÛŠé‹Æ“X•Ü].[“X•ÜCD] = [S_d“ü“`•[HF].[“X•ÜCD]'
	SET @agstrQuery = @agstrQuery + '  LEFT JOIN S_d“ü“`•[»ÌŞHF WITH(NOLOCK) '
	SET @agstrQuery = @agstrQuery + ' ON S_d“ü“`•[»ÌŞHF.Šé‹ÆCD=[S_d“ü“`•[HF].Šé‹ÆCD '
	SET @agstrQuery = @agstrQuery + ' AND S_d“ü“`•[»ÌŞHF.Šé‹Æ“`•[”Ô†=[S_d“ü“`•[HF].Šé‹Æ“`•[”Ô† '
	SET @agstrQuery = @agstrQuery + ' WHERE [W_DL_’Šo‘ÎÛŠé‹Æ“X•Ü].[SESSIONID] = '''+@varSessionId+''''
	SET @agstrQuery = @agstrQuery + ' AND [W_DL_’Šo‘ÎÛŠé‹Æ“X•Ü].[ì¬“ú] = '''+@varCreateDate+''''
	SET @agstrQuery = @agstrQuery + ' AND [W_DL_’Šo‘ÎÛŠé‹Æ“X•Ü].[ƒT[ƒo[–¼] = '''+@varServerName+''''
	SET @agstrQuery = @agstrQuery + ' AND [W_DL_’Šo‘ÎÛŠé‹Æ“X•Ü].[ƒpƒ^[ƒ“CD] = '+CONVERT(varchar, @numPatternCode)
	IF @numKigyoCode <> 0 --Šé‹Æw’è—L
	BEGIN
		SET @agstrQuery = @agstrQuery + ' AND [W_DL_’Šo‘ÎÛŠé‹Æ“X•Ü].[Šé‹ÆCD] = '+CONVERT(varchar, @numKigyoCode)
	END
	-- “ú•t‚É‚æ‚éi‚è‚İ
	IF @numStartup = 1 --d“üÀÑDL‰æ–Ê‹N“®
	BEGIN
		IF @varTargetDateF <> ''
			SET @agstrQuery = @agstrQuery + ' AND [S_d“ü“`•[HF].[' + @varDateColName + '] >= '''+@varTargetDateF+''''
		IF @varTargetDateT <> ''
			SET @agstrQuery = @agstrQuery + ' AND [S_d“ü“`•[HF].[' + @varDateColName + '] <= '''+@varTargetDateT+''''
	END
	ELSE
	BEGIN
		IF @varOutputBeginDate <> ''
			SET @agstrQuery = @agstrQuery + ' AND [S_d“ü“`•[HF].[' + @varDateColName + '] >= '''+@varOutputBeginDate+''''
		IF @numChushutsuKubun = 1 --XV•ª‚Ì‚İ
		BEGIN
			SET @agstrQuery = @agstrQuery + ' AND [S_d“ü“`•[HF].[XV“ú•t] < '''+@varProcessStartDateTime+''''
			SET @agstrQuery = @agstrQuery + ' AND [S_d“ü“`•[HF].[XV“ú•t] >= [W_DL_’Šo‘ÎÛŠé‹Æ“X•Ü].[’¼‹ß’èŠúo—Í¬Œ÷“ú]'
		END
		IF @numChushutsuKubun = 2 --ÅV”ƒŠ|Ï•ª
		BEGIN
			SET @agstrQuery = @agstrQuery + ' AND EXISTS '
			SET @agstrQuery = @agstrQuery + '(SELECT * FROM '
			SET @agstrQuery = @agstrQuery + '(SELECT [Šé‹ÆCD],[d“üæCD],IsNull(MAX([”ƒŠ|’÷”NŒ“ú]),'''') AS ”ƒŠ|’÷”NŒ“ú'
			SET @agstrQuery = @agstrQuery + ' FROM [S_”ƒŠ|’÷F] WITH(NOLOCK)'
			SET @agstrQuery = @agstrQuery + ' WHERE [XV“ú•t] < '''+@varProcessStartDateTime+''''
			SET @agstrQuery = @agstrQuery + ' GROUP BY [Šé‹ÆCD],[d“üæCD]'
			SET @agstrQuery = @agstrQuery + ') AS ÅV”ƒŠ|’÷'
			SET @agstrQuery = @agstrQuery + ' WHERE ÅV”ƒŠ|’÷.[Šé‹ÆCD] = [S_d“ü“`•[HF].[Šé‹ÆCD]'
			SET @agstrQuery = @agstrQuery + ' AND ÅV”ƒŠ|’÷.[d“üæCD] = [S_d“ü“`•[HF].[d“üæCD]'
			SET @agstrQuery = @agstrQuery + ' AND [S_d“ü“`•[HF].[¸Zd“ü“ú] > LEFT(CONVERT(varchar,DATEADD(m,-1,LEFT(ÅV”ƒŠ|’÷.”ƒŠ|’÷”NŒ“ú, 8)+''01''),111),8) + RIGHT(ÅV”ƒŠ|’÷.”ƒŠ|’÷”NŒ“ú, 2)'
			SET @agstrQuery = @agstrQuery + ' AND [S_d“ü“`•[HF].[¸Zd“ü“ú] <= ÅV”ƒŠ|’÷.”ƒŠ|’÷”NŒ“ú'
			SET @agstrQuery = @agstrQuery + ')'
		END
		IF @numChushutsuKubun = 3 --C³•s‰Â“`•[•ª
		BEGIN
			SET @agstrQuery = @agstrQuery + ' AND '
			SET @agstrQuery = @agstrQuery + '('
			SET @agstrQuery = @agstrQuery + '(EXISTS '
			SET @agstrQuery = @agstrQuery + '(SELECT * FROM [M_”ƒŠ|ºİÄÛ°Ù] AS d“üæ“`•[§Œä WITH(NOLOCK)'
			SET @agstrQuery = @agstrQuery + ' WHERE d“üæ“`•[§Œä.[Šé‹ÆCD] = [S_d“ü“`•[HF].[Šé‹ÆCD]'
			SET @agstrQuery = @agstrQuery + ' AND d“üæ“`•[§Œä.[d“üæCD] = [S_d“ü“`•[HF].[d“üæCD]'
			SET @agstrQuery = @agstrQuery + ' AND [S_d“ü“`•[HF].' + @varDateColName + ' <= CASE d“üæ“`•[§Œä.‹æ•ª WHEN 1 THEN CONVERT(varchar,DATEADD(d,- d“üæ“`•[§Œä.“ú”,GETDATE()),111) WHEN 2 THEN d“üæ“`•[§Œä.“ú•t ELSE '''' END'
			SET @agstrQuery = @agstrQuery + ')'
			SET @agstrQuery = @agstrQuery + ' OR EXISTS '
			SET @agstrQuery = @agstrQuery + '(SELECT * FROM [M_”ƒŠ|ºİÄÛ°Ù] AS Šé‹Æ“`•[§Œä WITH(NOLOCK)'
			SET @agstrQuery = @agstrQuery + ' WHERE Šé‹Æ“`•[§Œä.[Šé‹ÆCD] = [S_d“ü“`•[HF].[Šé‹ÆCD]'
			SET @agstrQuery = @agstrQuery + ' AND Šé‹Æ“`•[§Œä.[d“üæCD] = 0'
			SET @agstrQuery = @agstrQuery + ' AND [S_d“ü“`•[HF].' + @varDateColName + ' <= CASE Šé‹Æ“`•[§Œä.‹æ•ª WHEN 1 THEN CONVERT(varchar,DATEADD(d,- Šé‹Æ“`•[§Œä.“ú”,GETDATE()),111) WHEN 2 THEN Šé‹Æ“`•[§Œä.“ú•t ELSE '''' END'
			SET @agstrQuery = @agstrQuery + ' AND NOT EXISTS (SELECT * FROM [M_”ƒŠ|ºİÄÛ°Ù] AS d“üæ“`•[§Œä WITH(NOLOCK) WHERE d“üæ“`•[§Œä.[Šé‹ÆCD] = [S_d“ü“`•[HF].[Šé‹ÆCD] AND d“üæ“`•[§Œä.[d“üæCD] = [S_d“ü“`•[HF].[d“üæCD])'
			SET @agstrQuery = @agstrQuery + ')'
			SET @agstrQuery = @agstrQuery + ')'
			SET @agstrQuery = @agstrQuery + ' OR '
			SET @agstrQuery = @agstrQuery + '('
			SET @agstrQuery = @agstrQuery + '(EXISTS '
			SET @agstrQuery = @agstrQuery + '(SELECT * FROM [S_”„ã“`•[HF] WITH(NOLOCK)'
			SET @agstrQuery = @agstrQuery + ' WHERE [S_”„ã“`•[HF].[Šé‹ÆCD] = [S_d“ü“`•[HF].[Šé‹ÆCD]'
			SET @agstrQuery = @agstrQuery + ' AND [S_”„ã“`•[HF].[Šé‹Æ“`•[”Ô†] = [S_d“ü“`•[HF].[Šé‹Æ“`•[”Ô†]'
			SET @agstrQuery = @agstrQuery + ')'
			SET @agstrQuery = @agstrQuery + ' OR'
			SET @agstrQuery = @agstrQuery + ' EXISTS '
			SET @agstrQuery = @agstrQuery + '(SELECT * FROM'
			SET @agstrQuery = @agstrQuery + '(SELECT [d“üæCD],0 AS ‰c‹ÆŠCD FROM [M_d“üæ] WITH(NOLOCK) WHERE [”­’‹æ•ª] In (3,4)'
			SET @agstrQuery = @agstrQuery + ' UNION'
			SET @agstrQuery = @agstrQuery + ' SELECT [d“üæCD],[‰c‹ÆŠCD] FROM [M_d“üæ‰c‹ÆŠ] WITH(NOLOCK) WHERE [”­’‹æ•ª] In (3,4)'
			SET @agstrQuery = @agstrQuery + ') AS WK_–¢o‰×‹ÆÒ'
			SET @agstrQuery = @agstrQuery + ' WHERE WK_–¢o‰×‹ÆÒ.[d“üæCD] = [S_d“ü“`•[HF].[d“üæCD]'
			SET @agstrQuery = @agstrQuery + ' AND WK_–¢o‰×‹ÆÒ.[‰c‹ÆŠCD] = [S_d“ü“`•[HF].[d“üæ‰c‹ÆŠCD]'
			SET @agstrQuery = @agstrQuery + ')'
			SET @agstrQuery = @agstrQuery + ')'
			SET @agstrQuery = @agstrQuery + ' AND EXISTS '
			SET @agstrQuery = @agstrQuery + '(SELECT * FROM [M_Šé‹Æd“üæ] WITH(NOLOCK)'
			SET @agstrQuery = @agstrQuery + ' WHERE [M_Šé‹Æd“üæ].[Šé‹ÆCD] = [S_d“ü“`•[HF].[Šé‹ÆCD]'
			SET @agstrQuery = @agstrQuery + ' AND [M_Šé‹Æd“üæ].[d“üæCD] = [S_d“ü“`•[HF].[d“üæCD]'
			SET @agstrQuery = @agstrQuery + ' AND [M_Šé‹Æd“üæ].[“`•[§Œä‹æ•ª] >= 2'
			SET @agstrQuery = @agstrQuery + ')'
			SET @agstrQuery = @agstrQuery + ')'
			SET @agstrQuery = @agstrQuery + ' OR '
			SET @agstrQuery = @agstrQuery + '([S_d“ü“`•[HF].[”­’“ú] <> '''''
			SET @agstrQuery = @agstrQuery + ' AND EXISTS '
			SET @agstrQuery = @agstrQuery + '(SELECT * FROM [M_Šé‹Æd“üæ] WITH(NOLOCK)'
			SET @agstrQuery = @agstrQuery + ' WHERE [M_Šé‹Æd“üæ].[Šé‹ÆCD] = [S_d“ü“`•[HF].[Šé‹ÆCD]'
			SET @agstrQuery = @agstrQuery + ' AND [M_Šé‹Æd“üæ].[d“üæCD] = [S_d“ü“`•[HF].[d“üæCD]'
			SET @agstrQuery = @agstrQuery + ' AND [M_Šé‹Æd“üæ].[“`•[§Œä‹æ•ª] IN (1,2)'
			SET @agstrQuery = @agstrQuery + ')'
			SET @agstrQuery = @agstrQuery + ')'
			SET @agstrQuery = @agstrQuery + ' OR '
			SET @agstrQuery = @agstrQuery + ' EXISTS '
			SET @agstrQuery = @agstrQuery + '(SELECT * FROM '
			SET @agstrQuery = @agstrQuery + '(SELECT [Šé‹ÆCD],[d“üæCD],IsNull(MAX([”ƒŠ|’÷”NŒ“ú]),'''') AS ”ƒŠ|’÷”NŒ“ú'
			SET @agstrQuery = @agstrQuery + ' FROM [S_”ƒŠ|’÷F] WITH(NOLOCK)'
			SET @agstrQuery = @agstrQuery + ' WHERE [XV“ú•t] < '''+@varProcessStartDateTime+''''
			SET @agstrQuery = @agstrQuery + ' GROUP BY [Šé‹ÆCD],[d“üæCD]'
			SET @agstrQuery = @agstrQuery + ') AS ÅV”ƒŠ|’÷'
			SET @agstrQuery = @agstrQuery + ' WHERE ÅV”ƒŠ|’÷.[Šé‹ÆCD] = [S_d“ü“`•[HF].[Šé‹ÆCD]'
			SET @agstrQuery = @agstrQuery + ' AND ÅV”ƒŠ|’÷.[d“üæCD] = [S_d“ü“`•[HF].[d“üæCD]'
			SET @agstrQuery = @agstrQuery + ' AND [S_d“ü“`•[HF].[¸Zd“ü“ú] <= ISNULL(ÅV”ƒŠ|’÷.”ƒŠ|’÷”NŒ“ú, '''')'
			SET @agstrQuery = @agstrQuery + ')'
			SET @agstrQuery = @agstrQuery + ')'
			SET @agstrQuery = @agstrQuery + ' AND NOT EXISTS '
			SET @agstrQuery = @agstrQuery + '(SELECT * FROM [S_’Šod“ü“`•[] WITH(NOLOCK)'
			SET @agstrQuery = @agstrQuery + ' WHERE [S_’Šod“ü“`•[].[Šé‹ÆCD] = [S_d“ü“`•[HF].[Šé‹ÆCD]'
			SET @agstrQuery = @agstrQuery + ' AND [S_’Šod“ü“`•[].[Šé‹Æ“`•[”Ô†] = [S_d“ü“`•[HF].[Šé‹Æ“`•[”Ô†]'
			SET @agstrQuery = @agstrQuery + ')'
		END
		IF @numChushutsuKubun = 4 --–¢”ƒŠ|Ï•ª
		BEGIN
			SET @agstrQuery = @agstrQuery + ' AND EXISTS '
			SET @agstrQuery = @agstrQuery + '(SELECT * FROM '
			SET @agstrQuery = @agstrQuery + '(SELECT [Šé‹ÆCD],[d“üæCD],IsNull(MAX([”ƒŠ|’÷”NŒ“ú]),'''') AS ”ƒŠ|’÷”NŒ“ú'
			SET @agstrQuery = @agstrQuery + ' FROM [S_”ƒŠ|’÷F] WITH(NOLOCK)'
			SET @agstrQuery = @agstrQuery + ' WHERE [XV“ú•t] < '''+@varProcessStartDateTime+''''
			SET @agstrQuery = @agstrQuery + ' GROUP BY [Šé‹ÆCD],[d“üæCD]'
			SET @agstrQuery = @agstrQuery + ') AS ÅV”ƒŠ|’÷'
			SET @agstrQuery = @agstrQuery + ' WHERE ÅV”ƒŠ|’÷.[Šé‹ÆCD] = [S_d“ü“`•[HF].[Šé‹ÆCD]'
			SET @agstrQuery = @agstrQuery + ' AND ÅV”ƒŠ|’÷.[d“üæCD] = [S_d“ü“`•[HF].[d“üæCD]'
			SET @agstrQuery = @agstrQuery + ' AND [S_d“ü“`•[HF].' + @varDateColName + ' > ISNULL(ÅV”ƒŠ|’÷.”ƒŠ|’÷”NŒ“ú, '''')'
			SET @agstrQuery = @agstrQuery + ')'
		END
	END
	-- “`•[‹æ•ª‚É‚æ‚éi‚è‚İ
	IF @numDenpyoKubun = 2 --”­’“ü—Í•ª
	BEGIN
		SET @agstrQuery = @agstrQuery + ' AND [S_d“ü“`•[HF].[”­’“ú] <> '''''
	END
	IF @numDenpyoKubun = 3 --V‹K“`•[
	BEGIN
		SET @agstrQuery = @agstrQuery + ' AND [S_d“ü“`•[HF].[”­’“ú] = '''''
		SET @agstrQuery = @agstrQuery + ' AND [S_d“ü“`•[HF].[“`•[‹æ•ª] <> 2'
	END
	IF @numDenpyoKubun = 4 --’Ç‰Á“`•[
	BEGIN
		SET @agstrQuery = @agstrQuery + ' AND [S_d“ü“`•[HF].[”­’“ú] = '''''
		SET @agstrQuery = @agstrQuery + ' AND [S_d“ü“`•[HF].[“`•[‹æ•ª] = 0'
	END
	IF @numDenpyoKubun = 5 --•Ô•i“`•[
	BEGIN
		SET @agstrQuery = @agstrQuery + ' AND [S_d“ü“`•[HF].[“`•[‹æ•ª] = 1'
	END
	-- ‘I‘ğd“üæ‚É‚æ‚éi‚è‚İ
	IF @numExistsShiiresaki = 1
	BEGIN
		SET @agstrQuery = @agstrQuery + ' AND EXISTS '
		IF @numStartup = 1 --d“üÀÑDL‰æ–Ê‹N“®
		BEGIN
			SET @agstrQuery = @agstrQuery + '(SELECT * FROM [WS_d“üÀÑDL_ŒŸõğŒ_‘I‘ğd“üæ] WITH(NOLOCK)'
			SET @agstrQuery = @agstrQuery + ' WHERE [WS_d“üÀÑDL_ŒŸõğŒ_‘I‘ğd“üæ].[SESSIONID] = [W_DL_’Šo‘ÎÛŠé‹Æ“X•Ü].[SESSIONID]'
			SET @agstrQuery = @agstrQuery + ' AND [WS_d“üÀÑDL_ŒŸõğŒ_‘I‘ğd“üæ].[ì¬“ú] = [W_DL_’Šo‘ÎÛŠé‹Æ“X•Ü].[ì¬“ú]'
			SET @agstrQuery = @agstrQuery + ' AND [WS_d“üÀÑDL_ŒŸõğŒ_‘I‘ğd“üæ].[ƒT[ƒo[–¼] = [W_DL_’Šo‘ÎÛŠé‹Æ“X•Ü].[ƒT[ƒo[–¼]'
			SET @agstrQuery = @agstrQuery + ' AND [WS_d“üÀÑDL_ŒŸõğŒ_‘I‘ğd“üæ].[‘I‘ğd“üæCD] = [S_d“ü“`•[HF].[d“üæCD]'
			SET @agstrQuery = @agstrQuery + ')'
		END
		ELSE
		BEGIN
			SET @agstrQuery = @agstrQuery + '(SELECT * FROM [M_d“üÀÑDL_ŒŸõğŒ_‘I‘ğd“üæ] WITH(NOLOCK)'
			SET @agstrQuery = @agstrQuery + ' WHERE [M_d“üÀÑDL_ŒŸõğŒ_‘I‘ğd“üæ].[ÊßÀ°İCD] = [W_DL_’Šo‘ÎÛŠé‹Æ“X•Ü].[ƒpƒ^[ƒ“CD]'
			SET @agstrQuery = @agstrQuery + ' AND [M_d“üÀÑDL_ŒŸõğŒ_‘I‘ğd“üæ].[‘I‘ğd“üæCD] = [S_d“ü“`•[HF].[d“üæCD]'
			SET @agstrQuery = @agstrQuery + ')'
		END
	END
	-- ‘I‘ğ•”–å‚É‚æ‚éi‚è‚İ
	IF @numExistsBumon = 1
	BEGIN
		SET @agstrQuery = @agstrQuery + ' AND EXISTS '
		IF @numStartup = 1 --d“üÀÑDL‰æ–Ê‹N“®
		BEGIN
			SET @agstrQuery = @agstrQuery + '(SELECT * FROM [WS_d“üÀÑDL_ŒŸõğŒ_‘I‘ğ•”–å] WITH(NOLOCK)'
			SET @agstrQuery = @agstrQuery + ' WHERE [WS_d“üÀÑDL_ŒŸõğŒ_‘I‘ğ•”–å].[SESSIONID] = [W_DL_’Šo‘ÎÛŠé‹Æ“X•Ü].[SESSIONID]'
			SET @agstrQuery = @agstrQuery + ' AND [WS_d“üÀÑDL_ŒŸõğŒ_‘I‘ğ•”–å].[ì¬“ú] = [W_DL_’Šo‘ÎÛŠé‹Æ“X•Ü].[ì¬“ú]'
			SET @agstrQuery = @agstrQuery + ' AND [WS_d“üÀÑDL_ŒŸõğŒ_‘I‘ğ•”–å].[ƒT[ƒo[–¼] = [W_DL_’Šo‘ÎÛŠé‹Æ“X•Ü].[ƒT[ƒo[–¼]'
			SET @agstrQuery = @agstrQuery + ' AND [WS_d“üÀÑDL_ŒŸõğŒ_‘I‘ğ•”–å].[‘I‘ğŠé‹ÆCD] = [S_d“ü“`•[HF].[Šé‹ÆCD]'
			SET @agstrQuery = @agstrQuery + ' AND [WS_d“üÀÑDL_ŒŸõğŒ_‘I‘ğ•”–å].[‘I‘ğ“X•ÜCD] = [S_d“ü“`•[HF].[“X•ÜCD]'
			SET @agstrQuery = @agstrQuery + ' AND [WS_d“üÀÑDL_ŒŸõğŒ_‘I‘ğ•”–å].[‘I‘ğ•”–åCD] = [S_d“ü“`•[HF].[•”–åCD]'
			SET @agstrQuery = @agstrQuery + ')'
		END
		ELSE
		BEGIN
			SET @agstrQuery = @agstrQuery + '(SELECT * FROM [M_d“üÀÑDL_ŒŸõğŒ_‘I‘ğ•”–å] WITH(NOLOCK)'
			SET @agstrQuery = @agstrQuery + ' WHERE [M_d“üÀÑDL_ŒŸõğŒ_‘I‘ğ•”–å].[ÊßÀ°İCD] = [W_DL_’Šo‘ÎÛŠé‹Æ“X•Ü].[ƒpƒ^[ƒ“CD]'
			SET @agstrQuery = @agstrQuery + ' AND [M_d“üÀÑDL_ŒŸõğŒ_‘I‘ğ•”–å].[‘I‘ğŠé‹ÆCD] = [S_d“ü“`•[HF].[Šé‹ÆCD]'
			SET @agstrQuery = @agstrQuery + ' AND [M_d“üÀÑDL_ŒŸõğŒ_‘I‘ğ•”–å].[‘I‘ğ“X•ÜCD] = [S_d“ü“`•[HF].[“X•ÜCD]'
			SET @agstrQuery = @agstrQuery + ' AND [M_d“üÀÑDL_ŒŸõğŒ_‘I‘ğ•”–å].[‘I‘ğ•”–åCD] = [S_d“ü“`•[HF].[•”–åCD]'
			SET @agstrQuery = @agstrQuery + ')'
		END
	END
	-- ‘I‘ğ‰È–Ú‚É‚æ‚éi‚è‚İ
	IF @numExistsKamoku = 1
	BEGIN
		SET @agstrQuery = @agstrQuery + ' AND EXISTS '
		IF @numStartup = 1 --d“üÀÑDL‰æ–Ê‹N“®
		BEGIN
			SET @agstrQuery = @agstrQuery + '(SELECT * FROM [WS_d“üÀÑDL_ŒŸõğŒ_‘I‘ğ‰È–Ú] WITH(NOLOCK)'
			SET @agstrQuery = @agstrQuery + ' WHERE [WS_d“üÀÑDL_ŒŸõğŒ_‘I‘ğ‰È–Ú].[SESSIONID] = [W_DL_’Šo‘ÎÛŠé‹Æ“X•Ü].[SESSIONID]'
			SET @agstrQuery = @agstrQuery + ' AND [WS_d“üÀÑDL_ŒŸõğŒ_‘I‘ğ‰È–Ú].[ì¬“ú] = [W_DL_’Šo‘ÎÛŠé‹Æ“X•Ü].[ì¬“ú]'
			SET @agstrQuery = @agstrQuery + ' AND [WS_d“üÀÑDL_ŒŸõğŒ_‘I‘ğ‰È–Ú].[ƒT[ƒo[–¼] = [W_DL_’Šo‘ÎÛŠé‹Æ“X•Ü].[ƒT[ƒo[–¼]'
			SET @agstrQuery = @agstrQuery + ' AND [WS_d“üÀÑDL_ŒŸõğŒ_‘I‘ğ‰È–Ú].[‘I‘ğŠé‹ÆCD] = [S_d“ü“`•[HF].[Šé‹ÆCD]'
			SET @agstrQuery = @agstrQuery + ' AND [WS_d“üÀÑDL_ŒŸõğŒ_‘I‘ğ‰È–Ú].[‘I‘ğ‰È–ÚCD] = [S_d“ü“`•[HF].[‰È–ÚCD]'
			SET @agstrQuery = @agstrQuery + ')'
		END
		ELSE
		BEGIN
			SET @agstrQuery = @agstrQuery + '(SELECT * FROM [M_d“üÀÑDL_ŒŸõğŒ_‘I‘ğ‰È–Ú] WITH(NOLOCK)'
			SET @agstrQuery = @agstrQuery + ' WHERE [M_d“üÀÑDL_ŒŸõğŒ_‘I‘ğ‰È–Ú].[ÊßÀ°İCD] = [W_DL_’Šo‘ÎÛŠé‹Æ“X•Ü].[ƒpƒ^[ƒ“CD]'
			SET @agstrQuery = @agstrQuery + ' AND [M_d“üÀÑDL_ŒŸõğŒ_‘I‘ğ‰È–Ú].[‘I‘ğŠé‹ÆCD] = [S_d“ü“`•[HF].[Šé‹ÆCD]'
			SET @agstrQuery = @agstrQuery + ' AND [M_d“üÀÑDL_ŒŸõğŒ_‘I‘ğ‰È–Ú].[‘I‘ğ‰È–ÚCD] = [S_d“ü“`•[HF].[‰È–ÚCD]'
			SET @agstrQuery = @agstrQuery + ')'
		END
	END
	
	EXEC dbo.P_EXECSQL @agstrQuery, 'PS_W_DL_S_d“ü“`•[HFì¬1_”õl—L‚è'
	
	IF @@error = 0
	BEGIN
		RETURN 0
	END
	ELSE
	BEGIN
		RETURN -1
	END

END

GO
SET QUOTED_IDENTIFIER OFF
GO
SET ANSI_NULLS ON
GO
