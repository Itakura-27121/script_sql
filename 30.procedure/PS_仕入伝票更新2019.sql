SET QUOTED_IDENTIFIER ON 
GO
SET ANSI_NULLS ON 
GO

DROP PROCEDURE PS_仕入伝票更新2019
GO

CREATE  PROCEDURE PS_仕入伝票更新2019
	@CreateDateTime		varchar(26),		/* 作成日時 */
	@AspitId			nvarchar(60),		/* AspitID */
	@isModify			bit					/* 伝票訂正かどうか */
AS
/************************************************************************
 *  オブジェクト: [PS_仕入伝票更新2019]
 *  機能概要    : S_仕入伝票(HF,MF)の追加・更新
 *  引数        : @createDateTime : 作成日時
 *              : @aspitID        : AspitID
 *              : @isModify       : 伝票訂正かどうか（1:伝票訂正、0:伝票登録）
 *  戻り値      : エラーコード（正常時 0）
 *  備考        : [PS_仕入伝票更新2014] を基に作成
 *              : ※事前に[W_仕入伝票更新2019HF(MF)] を登録しておくこと。
 *  更新履歴    : Rev 19.7.12 No.18_015 軽減税率対応(s-57) 新規作成 by 松尾
 *              : Rev 24.2.29  help-11065 伝票訂正(返品伝票)と納品明細書の数量違い対応 by 白水
 *              : Rev 24.11.11 V2A9-868 納品明細書の改正電子帳簿保存法対応（s-1257）by 横尾
 ************************************************************************/

SET NoCount ON

/*------------------*/
/*		定義		*/
/*------------------*/

/* 処理対象ワークデータ */
DECLARE @kigyoCode			numeric(8, 0)	/* 企業CD */
DECLARE @denpyoNumber		numeric(8, 0)	/* 企業伝票番号 */
DECLARE @shiiresakiCode		numeric(8, 0)	/* 仕入先CD */
DECLARE @rowNumber			numeric(2, 0)	/* 行番号 */
DECLARE @seisanShiireDate	varchar(10)		/* 精算仕入日 */
DECLARE @userId				varchar(8)		/* ﾕｰｻﾞID */

/* 共通変数 */
DECLARE @intLoopCnt					int 			/* ﾙｰﾌﾟｶｳﾝﾀ */
DECLARE @varSysDate					varchar(19)		/* ｼｽﾃﾑ日付 */
DECLARE @intError					int				/* ｴﾗｰｺｰﾄﾞ */
DECLARE @intSoftomFlg				int         	/* ソフメリ対象企業ﾌﾗｸﾞ */
DECLARE @intUsingDayFlg				int         	/* 使用日利用フラグ */
DECLARE @intKowakeNyuryokuRiyouFlg	int				/* 小分け入力利用フラグ */
DECLARE @strKaikake					varchar(10)		/* 買掛締用 */

/* S_仕入伝票MF用変数 */
DECLARE @intKessan				int 			/* 決算日 */
DECLARE @intGetudoFlg			int 			/* 月度ﾌﾗｸﾞ */

/* 在庫調整(削除)用変数 */
DECLARE @vcrSyokuzaiCd		varchar(13)     /* 企業食材CD */
DECLARE @vcrKigyo			numeric(8,0)    /* 企業CD */
DECLARE @vcrTenpo			numeric(4,0)    /* 店舗CD */
DECLARE @vcrBumon			numeric(4,0)   	/* 部門CD */
DECLARE @vcrSu				money    		/* 数量 */
DECLARE @vcrTenpoKin		numeric(9,0)    /* 店舗金額 */
DECLARE @vcrTenpoTan		money    		/* 店舗金額 */
DECLARE @vcrHonbuKin		numeric(9,0)   	/* 本部金額 */
DECLARE @vcrHonbuTan		money   		/* 本部金額 */
DECLARE @vcrDate			varchar(10)    	/* 精算仕入日 */
DECLARE @vcrKbn				int		    	/* 伝票区分 */
DECLARE @vcrKeihiKeijoKbn	int		   		/* 経費科目在庫計上区分(0:計上しない、1:計上する) */
DECLARE @vcrKeihiKbn		int	    		/* 経費区分			   (0:仕入、	  1:経費) */
DECLARE @vcrTankaKbnS		int	    		/* 単価計算区分2	   (0:部門単位、  1:店舗単位) */
DECLARE @vcrDateShime		varchar(7)     	/* 在庫締日 */
DECLARE @vcrFromDateGetu	varchar(10)		/* 月度開始日 */
DECLARE @vcrToDateGetu		varchar(10)     /* 月度終了日 */
DECLARE @vcrDateTana		varchar(10)    	/* 対象月度の最新棚卸日 */

DECLARE @intZaikoFlg	int						/* 在庫ﾌﾗｸﾞ */
DECLARE @intWork_Z		int						/* 在庫ワーク変数 */
DECLARE @vcrDateTana_Saishin	varchar(10)    	/* 最新棚卸日 */
DECLARE @vcrGetsudo_From		varchar(10)     /* 月度範囲(From) */
DECLARE @vcrGetsudo_To 			varchar(10)     /* 月度範囲(TO) */
DECLARE @TsukiKbn 				int             /* 月区分 (0:当月,1:翌月) */
DECLARE @ShimeNengetsu 			varchar(7)		/* 締年月 */

/* 在庫調整(追加)用変数 */
DECLARE @vcrDate_Prev	varchar(10)					/* 精算仕入日(更新前) */
DECLARE @TsukiKbn_Prev	int							/* 月区分(更新前) (0:当月,1:翌月) */

DECLARE @intUpdateTypeOfLastShiire	int				/* 最終仕入更新区分 (0:更新なし、1:今回データで更新、2:既存仕入伝票データで更新) */
DECLARE @vcrGetsudoNext_From		varchar(10)     /* 翌月度範囲(From) */
DECLARE @vcrGetsudoNext_To 			varchar(10)     /* 翌月度範囲(TO) */
DECLARE @vcrTouLastShiireDate		varchar(10)		/* 当月末最終仕入日 */
DECLARE @vcrTouLastHonbuTanka		money			/* 当月末本部最終仕入単価 */
DECLARE @vcrTouLastTenpoTanka		money			/* 当月末最終仕入単価 */
DECLARE @vcrYokuLastShiireDate		varchar(10)		/* 翌月末最終仕入日 */
DECLARE @vcrYokuLastHonbuTanka		money			/* 翌月末本部最終仕入単価 */
DECLARE @vcrYokuLastTenpoTanka		money			/* 翌月末最終仕入単価 */

/* S_履歴_電子帳簿データHF/MF_納品明細書_企業登録用、S_電子帳簿データHF/MF_納品明細書_企業更新用変数 */
DECLARE @vcrDenpyoNumber			numeric(8, 0)	/* 企業伝票番号 */

/*------------------*/
/*	 	処理		*/
/*------------------*/

/* ■処理伝票ワークデータの取得（毎回JOINするのを避けるため） */
SELECT @kigyoCode        = HF.[企業CD]
      ,@denpyoNumber     = HF.[企業伝票番号]
	  ,@shiiresakiCode   = HF.[仕入先CD]
	  ,@rowNumber        = MF.[行番号]
	  ,@seisanShiireDate = HF.[精算仕入日]
	  ,@userId           = HF.[ﾕｰｻﾞID]
  FROM [W_仕入伝票更新2019HF] AS HF WITH(NOLOCK)
 INNER JOIN [W_仕入伝票更新2019MF] AS MF WITH(NOLOCK)
    ON MF.[作成日時]     = HF.[作成日時]
   AND MF.[AspitID]      = HF.[AspitID]
   AND MF.[企業CD]       = HF.[企業CD]
   AND MF.[企業伝票番号] = HF.[企業伝票番号]
 WHERE HF.[作成日時] = @createDateTime
   AND HF.[AspitID]  = @aspitId

/* ■決算日、月度フラグの取得 */
SELECT @intKessan    = [決算日]
	  ,@intGetudoFlg = [月度ﾌﾗｸﾞ]
  FROM [M_企業] WITH(NOLOCK)
 WHERE [企業CD] = @kigyoCode

IF @intKessan IS NULL 
	RETURN 100 
	
/* ■S_買掛締Fﾁｪｯｸ */
SET @strKaikake = ''
SELECT 
	@strKaikake = 買掛締年月日 
FROM 
	VK_買掛制御日
WHERE 
	仕入先CD     = @shiiresakiCode
AND 企業CD       = @kigyoCode
AND 買掛締年月日 >= @seisanShiireDate

IF @strKaikake<>'' 
	RETURN '9' + REPLACE(@strKaikake,'/','')

/*■ M_発注ｺﾝﾄﾛｰﾙよりｿﾌﾒﾘ対象かどうかのﾌﾗｸﾞを取得（取得できなかった場合は 0） */
SET @intSoftomFlg              = 0
SET @intUsingDayFlg            = 0
SET @intKowakeNyuryokuRiyouFlg = 0
SELECT @intSoftomFlg              = [ｿﾌﾒﾘ使用ﾌﾗｸﾞ]
	  ,@intUsingDayFlg            = [使用日利用区分]
	  ,@intKowakeNyuryokuRiyouFlg = [小分け入力利用区分]
  FROM [M_発注ｺﾝﾄﾛｰﾙ] WITH(NOLOCK)
 WHERE [企業CD] = @kigyoCode

/* ■M_在庫ｺﾝﾄﾛｰﾙが存在するか？ */
SET @intZaikoFlg = 0
SELECT @intZaikoFlg      = 1
	  ,@ShimeNengetsu    = [締年月]
	  ,@vcrKeihiKeijoKbn = [経費科目在庫計上区分]
	  ,@vcrTankaKbnS     = [単価計算区分2]
  FROM [M_在庫ｺﾝﾄﾛｰﾙ] WITH(NOLOCK)
 WHERE [企業CD] = @kigyoCode

/* M_在庫ｺﾝﾄﾛｰﾙが存在する企業のみ在庫締Fﾁｪｯｸを行う */
IF @intZaikoFlg = 1
BEGIN
	/* ①指定精算仕入日が締処理済みか？ */
	SET @strKaikake = NULL
	SELECT @strKaikake = [締年月]
	  FROM [M_在庫ｺﾝﾄﾛｰﾙ]
	 WHERE [企業CD] = @kigyoCode
	   AND [締年月] >= dbo.fn_GetGetsudo(@seisanShiireDate,@intKessan,@intGetudoFlg)
	
	/* 存在した場合、締処理済みｴﾗｰ */
	IF @strKaikake<>'' and Not @strKaikake IS NULL
	BEGIN 
		SELECT @vcrToDateGetu=終了日 FROM dbo.fn_GetGetsudoHanni(@strKaikake,@intKessan,@intGetudoFlg)
		RETURN '7' + REPLACE(@vcrToDateGetu,'/','')
	END
	
	/* ②指定精算仕入日が在庫管理期間内か？ */
	IF NOT @ShimeNengetsu IS NULL and @ShimeNengetsu<>''
	BEGIN
		SET @strKaikake = NULL
		SELECT 
			@strKaikake = LEFT(REPLACE(CONVERT(varchar,DATEADD(m,3,締年月 + '/01'),120),'-','/'),7)
		FROM 
			M_在庫ｺﾝﾄﾛｰﾙ
		WHERE 企業CD = @kigyoCode
		AND   	LEFT(REPLACE(CONVERT(varchar,DATEADD(m,2,締年月 + '/01'),120),'-','/'),7) < dbo.fn_GetGetsudo(@seisanShiireDate,@intKessan,@intGetudoFlg)
		
		/* 存在した場合、在庫管理期間外ｴﾗｰ */
		IF @strKaikake<>'' and Not @strKaikake IS NULL
		BEGIN 
			SELECT @vcrFromDateGetu=開始日 FROM dbo.fn_GetGetsudoHanni(@strKaikake,@intKessan,@intGetudoFlg)
			RETURN '8' + REPLACE(@vcrFromDateGetu,'/','')
		END
	END
	ELSE
	BEGIN
		SET @varSysDate=LEFT(REPLACE(CONVERT(varchar,DATEADD(m,-1,GETDATE()),120),'-','/'),10)			
		IF dbo.fn_GetGetsudo(@varSysDate,@intKessan,@intGetudoFlg)>dbo.fn_GetGetsudo(@seisanShiireDate,@intKessan,@intGetudoFlg)
		BEGIN 
			SET @varSysDate=LEFT(REPLACE(CONVERT(varchar,DATEADD(m,-2,GETDATE()),120),'-','/'),10)			
			SET @varSysDate = dbo.fn_GetGetsudo(@varSysDate,@intKessan,@intGetudoFlg)
			SELECT @vcrFromDateGetu=終了日 FROM dbo.fn_GetGetsudoHanni(@varSysDate,@intKessan,@intGetudoFlg)
			RETURN '6' + REPLACE(@vcrFromDateGetu,'/','')
		END
		
		SET @varSysDate=LEFT(REPLACE(CONVERT(varchar,GETDATE(),120),'-','/'),10)			
		IF dbo.fn_GetGetsudo(@varSysDate,@intKessan,@intGetudoFlg)<dbo.fn_GetGetsudo(@seisanShiireDate,@intKessan,@intGetudoFlg)
		BEGIN 
			SET @varSysDate=LEFT(REPLACE(CONVERT(varchar,DATEADD(m,1,GETDATE()),120),'-','/'),10)			
			SET @varSysDate = dbo.fn_GetGetsudo(@varSysDate,@intKessan,@intGetudoFlg)
			SELECT @vcrToDateGetu=開始日 FROM dbo.fn_GetGetsudoHanni(@varSysDate,@intKessan,@intGetudoFlg)
			RETURN '5' + REPLACE(@vcrToDateGetu,'/','')
		END
	END
END


/* SYSTEM日付取得 */
SET @varSysDate=REPLACE(CONVERT(varchar,GETDATE(),120),'-','/')

SET @vcrDate_Prev = ''

--------------------------------------------------------------------------------
--
-- ■ [M_在庫ｺﾝﾄﾛｰﾙ] が存在する企業の場合、在庫調整(削除) を行う
--
--------------------------------------------------------------------------------

IF @intZaikoFlg = 1
BEGIN
	/* 在庫調整(削除) */
	DECLARE csrKoushinSyokuzai CURSOR FOR 
	SELECT [S_仕入伝票HF].[企業CD]
		  ,[S_仕入伝票HF].[店舗CD]
		  ,[S_仕入伝票HF].[部門CD]
		  ,[S_仕入伝票MF].[企業食材CD]
		  ,[S_仕入伝票MF].[仕入数量]
		  ,[S_仕入伝票MF].[店舗仕入金額]
		  ,[S_仕入伝票MF].[仕入金額]
		  ,[S_仕入伝票HF].[精算仕入日]
		  ,[S_仕入伝票HF].[伝票区分]
		  ,[M_科目].[経費区分]
	  FROM [S_仕入伝票HF]
	 INNER JOIN [S_仕入伝票MF]
	    ON [S_仕入伝票MF].[企業CD]       = [S_仕入伝票HF].[企業CD]
	   AND [S_仕入伝票MF].[企業伝票番号] = [S_仕入伝票HF].[企業伝票番号]
	  LEFT JOIN [M_科目]
	    ON [M_科目].[企業CD] = [S_仕入伝票HF].[企業CD]
	   AND [M_科目].[科目CD] = [S_仕入伝票HF].[科目CD]
	 WHERE [S_仕入伝票HF].[企業CD]       = @kigyoCode
	   AND [S_仕入伝票HF].[企業伝票番号] = @denpyoNumber
	 ORDER BY
	       [S_仕入伝票HF].[企業CD]
		  ,[S_仕入伝票HF].[店舗CD]
		  ,[S_仕入伝票HF].[部門CD]
		  ,[S_仕入伝票HF].[精算仕入日]
		  ,[S_仕入伝票MF].[企業食材CD]
	
	/* カーソルのオープン */
	OPEN csrKoushinSyokuzai	
	
	/* レコードデータの読込み */
	FETCH NEXT FROM csrKoushinSyokuzai 
	      INTO @vcrKigyo,
			   @vcrTenpo,
			   @vcrBumon,
			   @vcrSyokuzaiCd,
			   @vcrSu,
			   @vcrTenpoKin,
			   @vcrHonbuKin,
			   @vcrDate,
			   @vcrKbn,
			   @vcrKeihiKbn
	
	/* 対象食材がある場合のみ処理 */
	IF @@FETCH_STATUS <> -1 
	BEGIN
		/* 精算仕入日(在庫調整(削除)時)の保持 */
		SET @vcrDate_Prev = @vcrDate
		
		/* 取得件数分繰り返す */
		WHILE @@FETCH_STATUS <> -1
		BEGIN
			/* 返品伝票については、仕入数量・店舗仕入金額・仕入金額の符号を逆転させる */
			IF @vcrKbn = 1
			BEGIN
				SET @vcrSu = -1 * @vcrSu
				SET @vcrTenpoKin = -1 * @vcrTenpoKin
				SET @vcrHonbuKin = -1 * @vcrHonbuKin
			END
			
			/* 経費区分在庫計上区分=0（計上しない）の場合、経費科目は数量・金額を更新しない */
			IF @vcrKeihiKeijoKbn = 0 and @vcrKeihiKbn = 1
			BEGIN
				SET @vcrSu = 0
				SET @vcrTenpoKin = 0
				SET @vcrHonbuKin = 0
			END
			
			/* 在庫ﾌｧｲﾙ存在ﾁｪｯｸ */
			SET @intWork_Z = 0
			SET @vcrDateShime = 0
			SELECT
				 @intWork_Z = COUNT(*)
				,@vcrDateShime = MAX(年月)
			FROM
				G_在庫F
			WHERE
				企業CD = @vcrKigyo
			AND 店舗CD = @vcrTenpo
			AND 部門CD = @vcrBumon
			AND 企業食材CD = @vcrSyokuzaiCd
			
			IF @ShimeNengetsu IS NULL OR @ShimeNengetsu = ''
			BEGIN	/* 在庫締年月が存在しない場合 */
				IF @intWork_Z = 0
					/* 在庫ファイルが存在しない場合はシステム日付-1ヶ月を使用する */
					SET @vcrDateShime = CONVERT(varchar(7),dbo.fn_GetGetsudo(REPLACE(CONVERT(varchar(10),DateAdd(m,-1,GETDATE()),120),'-','/'),@intKessan,@intGetudoFlg))
			END
			ELSE
			BEGIN	/* 在庫締年月が存在する場合 */
				IF @intWork_Z = 0
					/* 在庫ファイルが存在しない場合は在庫締年月+1ヶ月を使用する */
					SET @vcrDateShime = REPLACE(CONVERT(varchar(7),DateAdd(m,1,CONVERT(datetime,@ShimeNengetsu + '/01')),120),'-','/')
			END
			
			/* 最新棚卸日の取得 */
			SET @vcrDateTana_Saishin = '0000/00/00'
			SELECT
				@vcrDateTana_Saishin = ISNULL(MAX(年月日),'0000/00/00')
			FROM
				G_棚卸F
			WHERE
				企業CD = @vcrKigyo
			AND 店舗CD = @vcrTenpo
			AND 部門CD = @vcrBumon
			AND 企業食材CD = @vcrSyokuzaiCd
			
			/* 処理対象期間の取得 */
			SELECT
				 @vcrGetsudo_From = 開始日
				,@vcrGetsudo_To = 終了日
			FROM
				dbo.fn_GetGetsudoHanni(@vcrDateShime,@intKessan,@intGetudoFlg)
			
			/* 処理対象月最新棚卸日の取得 */
			SET @vcrDateTana = '0000/00/00'
			SELECT
				@vcrDateTana = ISNULL(MAX(年月日),'0000/00/00')
			FROM
				G_棚卸F
			WHERE
				企業CD = @vcrKigyo
			AND 店舗CD = @vcrTenpo
			AND 部門CD = @vcrBumon
			AND 企業食材CD = @vcrSyokuzaiCd
			AND 年月日 BETWEEN @vcrGetsudo_From AND @vcrGetsudo_To
			
			/* 対象月判定 */
			IF dbo.fn_GetGetsudo(@vcrDate,@intKessan,@intGetudoFlg) = @vcrDateShime 
				SET @TsukiKbn = 0		/* 当月 */
			ELSE
				IF dbo.fn_GetGetsudo(@vcrDate,@intKessan,@intGetudoFlg) = REPLACE(CONVERT(varchar(7),DateAdd(m,1,CONVERT(datetime,@vcrDateShime + '/01')),120),'-','/') 
					SET @TsukiKbn = 1	/* 翌月 */
				ELSE
					BEGIN
						SET @intError =  CONVERT(int,'4' + SUBSTRING(@vcrDateShime,1,4) + SUBSTRING(@vcrDateShime,6,2))		/* 前々月の締処理が行われていない */
						GOTO Error_RollBack
					END
			
			/* 在庫F更新（今回登録金額を差し引く） */
			UPDATE G_在庫F SET
				   [当月仕入入庫数]			= [当月仕入入庫数]			- CASE WHEN @TsukiKbn = 0 THEN @vcrSu ELSE 0 END
				  ,[当月仕入入庫金額]		= [当月仕入入庫金額]		- CASE WHEN @TsukiKbn = 0 THEN @vcrTenpoKin ELSE 0 END
				  ,[当月本部仕入入庫金額]	= [当月本部仕入入庫金額]	- CASE WHEN @TsukiKbn = 0 THEN @vcrHonbuKin ELSE 0 END
				  ,[翌月仕入入庫数]			= [翌月仕入入庫数]			- CASE WHEN @TsukiKbn = 1 THEN @vcrSu ELSE 0 END
				  ,[翌月仕入入庫金額]		= [翌月仕入入庫金額]		- CASE WHEN @TsukiKbn = 1 THEN @vcrTenpoKin ELSE 0 END
				  ,[翌月本部仕入入庫金額]	= [翌月本部仕入入庫金額]	- CASE WHEN @TsukiKbn = 1 THEN @vcrHonbuKin ELSE 0 END
				  ,[現在庫数]				= [現在庫数]				- CASE WHEN @vcrDate > @vcrDateTana_Saishin THEN @vcrSu ELSE 0 END
				  ,[現在庫金額]				= [現在庫金額]				- CASE WHEN @vcrDate > @vcrDateTana_Saishin THEN @vcrTenpoKin ELSE 0 END
				  ,[当月棚卸出庫数]			= [当月棚卸出庫数]			- CASE WHEN @vcrDate <= @vcrDateTana AND @TsukiKbn = 0 THEN @vcrSu ELSE 0 END
				  ,[当月棚卸出庫金額]		= [当月棚卸出庫金額]		- CASE WHEN @vcrDate <= @vcrDateTana AND @TsukiKbn = 0 THEN @vcrTenpoKin ELSE 0 END
				  ,[翌月棚卸出庫数]			= [翌月棚卸出庫数]			- CASE WHEN @vcrDate <= @vcrDateTana_Saishin AND ((@TsukiKbn = 1) OR (@TsukiKbn = 0 AND '0000/00/00' = @vcrDateTana))
				   													           THEN @vcrSu
				   											                   ELSE 0
				   											              END
				  ,[翌月棚卸出庫金額]		= 翌月棚卸出庫金額			- CASE WHEN @vcrDate <= @vcrDateTana_Saishin AND ((@TsukiKbn = 1) OR (@TsukiKbn = 0 AND '0000/00/00' = @vcrDateTana))
				   											                   THEN @vcrTenpoKin
				   											                   ELSE 0
				   											              END
				  ,[ﾕｰｻﾞID]					= @userID
				  ,[更新日付]				= @varSysDate
			 WHERE [企業CD]     = @vcrKigyo
			   AND [店舗CD]     = @vcrTenpo
			   AND [部門CD]     = @vcrBumon
			   AND [企業食材CD] = @vcrSyokuzaiCd
			
			IF @@error <> 0 GOTO Error_RollBack
			
			/* レコードデータの読込み */
			FETCH NEXT FROM csrKoushinSyokuzai 
			      INTO @vcrKigyo,
					   @vcrTenpo,
					   @vcrBumon,
					   @vcrSyokuzaiCd,
					   @vcrSu,
					   @vcrTenpoKin,
					   @vcrHonbuKin,
					   @vcrDate,
					   @vcrKbn,
					   @vcrKeihiKbn
		END
	END
	
	/* カーソルを閉じる */
	Close csrKoushinSyokuzai
	
	/* カーソルを削除 */
	DEALLOCATE csrKoushinSyokuzai
END
	
--------------------------------------------------------------------------------
--
-- ■ [S_仕入伝票HF]、[S_仕入伝票ｻﾌﾞHF] の登録/更新
--
--------------------------------------------------------------------------------

SET @intError = 54				/* 実行番号のｾｯﾄ*/
 MERGE INTO [S_仕入伝票HF] USING
	  (SELECT [企業CD]
	         ,[企業伝票番号]
			 ,[元企業伝票番号]
			 ,[仕入先伝票番号]
			 ,[店舗CD]
			 ,[部門CD]
			 ,[仕入先CD]
			 ,[仕入先営業所CD]
		     ,[科目CD]
		     ,[発注日]
		     ,[仕入日]
		     ,[精算仕入日]
		     ,[検品区分]
		     ,[伝票区分]
		     ,[支払区分]
		     ,[店舗伝票合計金額]
		     ,[店舗伝票外税対象金額]
		     ,[店舗伝票外税消費税金額]
		     ,[伝票合計金額]
		     ,[伝票外税対象金額]
		     ,[伝票外税消費税金額]
		     ,@varSysDate AS 検品日時
		     ,[更新ﾌﾗｸﾞ]
		     ,0 AS 伝票発行区分
		     ,[備考]
			 ,[備考区分]
		     ,[摘要設定]
		     ,[ﾕｰｻﾞID]
		     ,@varSysDate AS 更新日付
			 ,[返品元年月]
			 ,[旧税率ﾌﾗｸﾞ]
			 ,[店舗伝票外税対象金額_標準税率対象]
			 ,[店舗伝票外税対象金額_軽減税率対象]
			 ,[店舗伝票外税消費税金額_標準税率対象]
			 ,[店舗伝票外税消費税金額_軽減税率対象]
			 ,[伝票外税対象金額_標準税率対象]
			 ,[伝票外税対象金額_軽減税率対象]
			 ,[伝票外税消費税金額_標準税率対象]
			 ,[伝票外税消費税金額_軽減税率対象]
	     FROM [W_仕入伝票更新2019HF] WITH(NOLOCK)
		WHERE [作成日時] = @createDateTime
		  AND [AspitID]  = @aspitId
	  ) AS WORK
    ON WORK.企業CD       = [S_仕入伝票HF].[企業CD]
   AND WORK.企業伝票番号 = [S_仕入伝票HF].[企業伝票番号]
  WHEN MATCHED THEN
       UPDATE SET
	          [精算仕入日]                          = WORK.精算仕入日
			 ,[科目CD]                              = WORK.科目CD
			 ,[店舗伝票合計金額]                    = WORK.店舗伝票合計金額
			 ,[店舗伝票外税対象金額]                = WORK.店舗伝票外税対象金額
		     ,[店舗伝票外税消費税金額]              = WORK.店舗伝票外税消費税金額
		     ,[伝票合計金額]                        = WORK.伝票合計金額
		     ,[伝票外税対象金額]                    = WORK.伝票外税対象金額
		     ,[伝票外税消費税金額]                  = WORK.伝票外税消費税金額
		     ,[検品日時]                            = WORK.検品日時
		     ,[更新ﾌﾗｸﾞ]                            = CASE WHEN [S_仕入伝票HF].[更新ﾌﾗｸﾞ] = 9 THEN 2 ELSE [S_仕入伝票HF].[更新ﾌﾗｸﾞ] END
		     ,[備考]                                = CASE WHEN WORK.備考区分 = 1 THEN WORK.備考 ELSE [S_仕入伝票HF].[備考] END
		     ,[ﾕｰｻﾞID]                              = WORK.ﾕｰｻﾞID
		     ,[更新日付]                            = WORK.更新日付
			 ,[返品元年月]                          = WORK.返品元年月
			 ,[旧税率ﾌﾗｸﾞ]                          = WORK.旧税率ﾌﾗｸﾞ
			 ,[店舗伝票外税対象金額_標準税率対象]   = WORK.店舗伝票外税対象金額_標準税率対象
			 ,[店舗伝票外税対象金額_軽減税率対象]   = WORK.店舗伝票外税対象金額_軽減税率対象
			 ,[店舗伝票外税消費税金額_標準税率対象] = WORK.店舗伝票外税消費税金額_標準税率対象
			 ,[店舗伝票外税消費税金額_軽減税率対象] = WORK.店舗伝票外税消費税金額_軽減税率対象
			 ,[伝票外税対象金額_標準税率対象]       = WORK.伝票外税対象金額_標準税率対象
			 ,[伝票外税対象金額_軽減税率対象]       = WORK.伝票外税対象金額_軽減税率対象
			 ,[伝票外税消費税金額_標準税率対象]     = WORK.伝票外税消費税金額_標準税率対象
			 ,[伝票外税消費税金額_軽減税率対象]     = WORK.伝票外税消費税金額_軽減税率対象
  WHEN NOT MATCHED THEN
       INSERT ([企業CD]
	          ,[企業伝票番号]
			  ,[元企業伝票番号]
			  ,[仕入先伝票番号]
			  ,[店舗CD]
			  ,[部門CD]
			  ,[仕入先CD]
			  ,[仕入先営業所CD]
		      ,[科目CD]
		      ,[発注日]
		      ,[仕入日]
		      ,[精算仕入日]
		      ,[検品区分]
		      ,[伝票区分]
		      ,[支払区分]
		      ,[店舗伝票合計金額]
		      ,[店舗伝票外税対象金額]
		      ,[店舗伝票外税消費税金額]
		      ,[伝票合計金額]
		      ,[伝票外税対象金額]
		      ,[伝票外税消費税金額]
		      ,[検品日時]
		      ,[更新ﾌﾗｸﾞ]
		      ,[伝票発行区分]
		      ,[備考]
		      ,[摘要設定]
		      ,[ﾕｰｻﾞID]
		      ,[更新日付]
			  ,[返品元年月]
			  ,[旧税率ﾌﾗｸﾞ]
			  ,[店舗伝票外税対象金額_標準税率対象]
			  ,[店舗伝票外税対象金額_軽減税率対象]
			  ,[店舗伝票外税消費税金額_標準税率対象]
			  ,[店舗伝票外税消費税金額_軽減税率対象]
			  ,[伝票外税対象金額_標準税率対象]
			  ,[伝票外税対象金額_軽減税率対象]
			  ,[伝票外税消費税金額_標準税率対象]
			  ,[伝票外税消費税金額_軽減税率対象]
			  )
	   VALUES (
	           WORK.企業CD
	          ,WORK.企業伝票番号
			  ,WORK.元企業伝票番号
			  ,WORK.仕入先伝票番号
			  ,WORK.店舗CD
			  ,WORK.部門CD
			  ,WORK.仕入先CD
			  ,WORK.仕入先営業所CD
		      ,WORK.科目CD
		      ,WORK.発注日
		      ,WORK.仕入日
		      ,WORK.精算仕入日
		      ,WORK.検品区分
		      ,WORK.伝票区分
		      ,WORK.支払区分
		      ,WORK.店舗伝票合計金額
		      ,WORK.店舗伝票外税対象金額
		      ,WORK.店舗伝票外税消費税金額
		      ,WORK.伝票合計金額
		      ,WORK.伝票外税対象金額
		      ,WORK.伝票外税消費税金額
		      ,WORK.検品日時
		      ,WORK.更新ﾌﾗｸﾞ
		      ,WORK.伝票発行区分
		      ,WORK.備考
		      ,WORK.摘要設定
		      ,WORK.ﾕｰｻﾞID
		      ,WORK.更新日付
			  ,WORK.返品元年月
			  ,WORK.旧税率ﾌﾗｸﾞ
			  ,WORK.店舗伝票外税対象金額_標準税率対象
			  ,WORK.店舗伝票外税対象金額_軽減税率対象
			  ,WORK.店舗伝票外税消費税金額_標準税率対象
			  ,WORK.店舗伝票外税消費税金額_軽減税率対象
			  ,WORK.伝票外税対象金額_標準税率対象
			  ,WORK.伝票外税対象金額_軽減税率対象
			  ,WORK.伝票外税消費税金額_標準税率対象
			  ,WORK.伝票外税消費税金額_軽減税率対象
	          );
IF @@error <> 0 GOTO Error_RollBack
	
 MERGE INTO [S_仕入伝票ｻﾌﾞHF] USING
      (SELECT [企業CD]
 	 	     ,[企業伝票番号]
 	 	     ,[配送ﾊﾟﾀｰﾝCD]
 	 	     ,[消費税率]
 	 	     ,[伝票内税消費税金額]
 	 	     ,[店舗伝票内税消費税金額]
 	 	     ,[ﾕｰｻﾞID]
 	 	     ,@varSysDate AS 更新日付
			 ,[消費税率_軽減]
			 ,[店舗伝票内税対象金額]
			 ,[店舗伝票内税対象金額_標準税率対象]
			 ,[店舗伝票内税対象金額_軽減税率対象]
			 ,[店舗伝票内税消費税金額_標準税率対象]
			 ,[店舗伝票内税消費税金額_軽減税率対象]
			 ,[伝票内税対象金額]
			 ,[伝票内税対象金額_標準税率対象]
			 ,[伝票内税対象金額_軽減税率対象]
			 ,[伝票内税消費税金額_標準税率対象]
			 ,[伝票内税消費税金額_軽減税率対象]
			 ,[伝票非課税対象金額]
			 ,[店舗伝票非課税対象金額]
		 FROM [W_仕入伝票更新2019HF] WITH(NOLOCK)
		WHERE [作成日時] = @createDateTime
		  AND [AspitID]  = @aspitId
 	  ) AS WORK
    ON WORK.企業CD       = [S_仕入伝票ｻﾌﾞHF].[企業CD]
   AND WORK.企業伝票番号 = [S_仕入伝票ｻﾌﾞHF].[企業伝票番号]
  WHEN MATCHED THEN
 	   UPDATE SET
 		      [配送ﾊﾟﾀｰﾝCD]                         = WORK.配送ﾊﾟﾀｰﾝCD
 			 ,[消費税率]                            = WORK.消費税率
 			 ,[伝票内税消費税金額]                  = WORK.伝票内税消費税金額
 			 ,[店舗伝票内税消費税金額]              = WORK.店舗伝票内税消費税金額
 			 ,[ﾕｰｻﾞID]                              = WORK.ﾕｰｻﾞID
 			 ,[更新日付]                            = WORK.更新日付
			 ,[消費税率_軽減]                       = WORK.消費税率_軽減
			 ,[店舗伝票内税対象金額]                = WORK.店舗伝票内税対象金額
			 ,[店舗伝票内税対象金額_標準税率対象]   = WORK.店舗伝票内税対象金額_標準税率対象
			 ,[店舗伝票内税対象金額_軽減税率対象]   = WORK.店舗伝票内税対象金額_軽減税率対象
			 ,[店舗伝票内税消費税金額_標準税率対象] = WORK.店舗伝票内税消費税金額_標準税率対象
			 ,[店舗伝票内税消費税金額_軽減税率対象] = WORK.店舗伝票内税消費税金額_軽減税率対象
			 ,[伝票内税対象金額]                    = WORK.伝票内税対象金額
			 ,[伝票内税対象金額_標準税率対象]       = WORK.伝票内税対象金額_標準税率対象
			 ,[伝票内税対象金額_軽減税率対象]       = WORK.伝票内税対象金額_軽減税率対象
			 ,[伝票内税消費税金額_標準税率対象]     = WORK.伝票内税消費税金額_標準税率対象
			 ,[伝票内税消費税金額_軽減税率対象]     = WORK.伝票内税消費税金額_軽減税率対象
			 ,[伝票非課税対象金額]                  = WORK.伝票非課税対象金額
			 ,[店舗伝票非課税対象金額]              = WORK.店舗伝票非課税対象金額
  WHEN NOT MATCHED THEN
       INSERT (
               [企業CD]
              ,[企業伝票番号]
              ,[配送ﾊﾟﾀｰﾝCD]
              ,[消費税率]
              ,[伝票内税消費税金額]
              ,[店舗伝票内税消費税金額]
              ,[ﾕｰｻﾞID]
              ,[更新日付]
			  ,[消費税率_軽減]
			  ,[店舗伝票内税対象金額]
			  ,[店舗伝票内税対象金額_標準税率対象]
			  ,[店舗伝票内税対象金額_軽減税率対象]
			  ,[店舗伝票内税消費税金額_標準税率対象]
			  ,[店舗伝票内税消費税金額_軽減税率対象]
			  ,[伝票内税対象金額]
			  ,[伝票内税対象金額_標準税率対象]
			  ,[伝票内税対象金額_軽減税率対象]
			  ,[伝票内税消費税金額_標準税率対象]
			  ,[伝票内税消費税金額_軽減税率対象]
			  ,[伝票非課税対象金額]
			  ,[店舗伝票非課税対象金額]
              )
       VALUES (
               WORK.企業CD
              ,WORK.企業伝票番号
              ,WORK.配送ﾊﾟﾀｰﾝCD
              ,WORK.消費税率
              ,WORK.伝票内税消費税金額
              ,WORK.店舗伝票内税消費税金額
              ,WORK.ﾕｰｻﾞID
              ,WORK.更新日付
			  ,WORK.消費税率_軽減
			  ,WORK.店舗伝票内税対象金額
			  ,WORK.店舗伝票内税対象金額_標準税率対象
			  ,WORK.店舗伝票内税対象金額_軽減税率対象
			  ,WORK.店舗伝票内税消費税金額_標準税率対象
			  ,WORK.店舗伝票内税消費税金額_軽減税率対象
			  ,WORK.伝票内税対象金額
			  ,WORK.伝票内税対象金額_標準税率対象
			  ,WORK.伝票内税対象金額_軽減税率対象
			  ,WORK.伝票内税消費税金額_標準税率対象
			  ,WORK.伝票内税消費税金額_軽減税率対象
			  ,WORK.伝票非課税対象金額
			  ,WORK.店舗伝票非課税対象金額
              );
IF @@error <> 0 GOTO Error_RollBack

--------------------------------------------------------------------------------
--
-- ■ [S_仕入伝票MF]、[S_仕入伝票ｻﾌﾞMF] の登録/更新
--
--------------------------------------------------------------------------------

MERGE INTO [S_仕入伝票MF] USING
	(SELECT [企業CD]
		   ,[企業伝票番号]
		   ,[行番号]
		   ,[企業食材CD]
		   ,[業者食材CD]
		   ,[発注数量]
		   ,[出荷数量]
		   ,[仕入数量]
		   ,[店舗仕入単価]
		   ,[店舗仕入金額]
		   ,[仕入単価]
		   ,[仕入金額]
		   ,[摘要CD]
		   ,[摘要文言]
		   ,[ﾕｰｻﾞID]
		   ,@varSysDate AS 更新日付
		   ,[消費税区分]
		   ,[消費税率区分]
		   ,[税抜単価]
		   ,[店舗税抜単価]
		   ,[単価消費税]
		   ,[店舗単価消費税]
	   FROM [W_仕入伝票更新2019MF] WITH(NOLOCK)
	  WHERE [作成日時] = @createDateTime
	    AND [AspitID]  = @aspitId
	) AS WORK
ON WORK.企業CD       = [S_仕入伝票MF].[企業CD]
AND WORK.企業伝票番号 = [S_仕入伝票MF].[企業伝票番号]
AND WORK.行番号       = [S_仕入伝票MF].[行番号]
WHEN MATCHED THEN
	UPDATE SET
	       [仕入数量]       = WORK.仕入数量
		  ,[店舗仕入単価]   = WORK.店舗仕入単価
		  ,[店舗仕入金額]   = WORK.店舗仕入金額
		  ,[仕入単価]       = WORK.仕入単価
		  ,[仕入金額]       = WORK.仕入金額
		  ,[ﾕｰｻﾞID]         = WORK.ﾕｰｻﾞID
		  ,[更新日付]       = WORK.更新日付
		  ,[消費税区分]     = WORK.消費税区分
		  ,[消費税率区分]   = WORK.消費税率区分
		  ,[税抜単価]       = WORK.税抜単価
		  ,[店舗税抜単価]   = WORK.店舗税抜単価
		  ,[単価消費税]     = WORK.単価消費税
		  ,[店舗単価消費税] = WORK.店舗単価消費税
WHEN NOT MATCHED THEN
	INSERT (
		    [企業CD]
		   ,[企業伝票番号]
		   ,[行番号]
		   ,[企業食材CD]
		   ,[業者食材CD]
		   ,[発注数量]
		   ,[出荷数量]
		   ,[仕入数量]
		   ,[店舗仕入単価]
		   ,[店舗仕入金額]
		   ,[仕入単価]
		   ,[仕入金額]
		   ,[摘要CD]
		   ,[摘要文言]
		   ,[ﾕｰｻﾞID]
		   ,[更新日付]
		   ,[消費税区分]
		   ,[消費税率区分]
		   ,[税抜単価]
		   ,[店舗税抜単価]
		   ,[単価消費税]
		   ,[店舗単価消費税]
		   )
	VALUES (
		    WORK.企業CD
		   ,WORK.企業伝票番号
		   ,WORK.行番号
		   ,WORK.企業食材CD
		   ,WORK.業者食材CD
		   ,WORK.発注数量
		   ,WORK.出荷数量
		   ,WORK.仕入数量
		   ,WORK.店舗仕入単価
		   ,WORK.店舗仕入金額
		   ,WORK.仕入単価
		   ,WORK.仕入金額
		   ,WORK.摘要CD
		   ,WORK.摘要文言
		   ,WORK.ﾕｰｻﾞID
		   ,WORK.更新日付
		   ,WORK.消費税区分
		   ,WORK.消費税率区分
		   ,WORK.税抜単価
		   ,WORK.店舗税抜単価
		   ,WORK.単価消費税
		   ,WORK.店舗単価消費税
		   );
IF @@error <> 0 GOTO Error_RollBack

/* (ｻﾌﾞMFの登録/更新は ｿﾌﾒﾘ使用 または 使用日利用 または 小分け入力利用 の場合のみ) */
IF @intSoftomFlg = 1 OR @intUsingDayFlg <> 0 OR @intKowakeNyuryokuRiyouFlg <> 0
BEGIN
	SET @intError = 104			/* 実行番号のｾｯﾄ*/
		MERGE INTO [S_仕入伝票ｻﾌﾞMF] USING
		    (SELECT [企業CD]
			       ,[企業伝票番号]
			       ,[行番号]
			       ,0 AS 発注書兼納品書番号
			       ,[実施日]
			       ,[食種名]
			       ,[提供時間CD]
			       ,[料理名]
			       ,'' AS 発注者
			       ,'' AS 責任者
			       ,[小分け行番号]
			       ,[ﾕｰｻﾞID]
			       ,@varSysDate AS 更新日付
			   FROM [W_仕入伝票更新2019MF] WITH(NOLOCK)
			  WHERE [作成日時] = @createDateTime
			    AND [AspitID]  = @aspitId
		    ) AS WORK
		ON WORK.企業CD       = [S_仕入伝票ｻﾌﾞMF].[企業CD]
		AND WORK.企業伝票番号 = [S_仕入伝票ｻﾌﾞMF].[企業伝票番号]
		AND WORK.行番号       = [S_仕入伝票ｻﾌﾞMF].[行番号]
		WHEN MATCHED THEN
		    UPDATE SET
			        実施日   = WORK.実施日
		            ,ﾕｰｻﾞID   = WORK.ﾕｰｻﾞID
		            ,更新日付 = WORK.更新日付
		WHEN NOT MATCHED THEN
		    INSERT (
			        [企業CD]
			       ,[企業伝票番号]
			       ,[行番号]
			       ,[発注書兼納品書番号]
			       ,[実施日]
			       ,[食種名]
			       ,[提供時間CD]
			       ,[料理名]
			       ,[発注者]
			       ,[責任者]
			       ,[小分け行番号]
			       ,[ﾕｰｻﾞID]
			       ,[更新日付]
			       )
			VALUES (
			        WORK.企業CD
			       ,WORK.企業伝票番号
			       ,WORK.行番号
			       ,WORK.発注書兼納品書番号
			       ,WORK.実施日
			       ,WORK.食種名
			       ,WORK.提供時間CD
			       ,WORK.料理名
			       ,WORK.発注者
			       ,WORK.責任者
			       ,WORK.小分け行番号
			       ,WORK.ﾕｰｻﾞID
			       ,WORK.更新日付
			       );
	IF @@error <> 0 GOTO Error_RollBack
END

--------------------------------------------------------------------------------
--
-- ■ [S_入出荷予定伝票HF]、[S_入出荷予定伝票ｻﾌﾞHF] の登録/更新
--
--------------------------------------------------------------------------------
DECLARE @numShukkaFixedFlag numeric(1, 0)	/* [S_入出荷予定伝票HF].[出荷確定ﾌﾗｸﾞ] */
SET @numShukkaFixedFlag = 0

SELECT @numShukkaFixedFlag = ISNULL([S_入出荷予定伝票HF].[出荷確定ﾌﾗｸﾞ], 0)
  FROM [W_仕入伝票更新2019HF] WITH(NOLOCK)
  LEFT JOIN [S_入出荷予定伝票HF]
    ON [S_入出荷予定伝票HF].[企業CD]       = [W_仕入伝票更新2019HF].[企業CD]
   AND [S_入出荷予定伝票HF].[企業伝票番号] = [W_仕入伝票更新2019HF].[企業伝票番号]
 WHERE [W_仕入伝票更新2019HF].[作成日時] = @createDateTime
   AND [W_仕入伝票更新2019HF].[AspitID]  = @aspitId

IF @numShukkaFixedFlag = 0	/* 伝票データ無し、または未出荷の場合のみ登録（更新）処理を実施 */
BEGIN
	SET @intError = 74			/* 実行番号のｾｯﾄ*/
	 MERGE INTO [S_入出荷予定伝票HF] USING
		  (SELECT [企業CD]
				 ,[企業伝票番号]
				 ,[元企業伝票番号]
				 ,[仕入先伝票番号]
				 ,[店舗CD]
				 ,[部門CD]
				 ,[仕入先CD]
				 ,[仕入先営業所CD]
				 ,[科目CD]
				 ,[発注日]
				 ,[仕入日]
				 ,[精算仕入日]
				 ,[検品区分]
				 ,[伝票区分]
				 ,[支払区分]
				 ,0 AS 出荷確定ﾌﾗｸﾞ
				 ,0 AS 出荷修正ﾌﾗｸﾞ
				 ,1 AS 検品ﾌﾗｸﾞ
				 ,TMP_明細件数.明細件数
				 ,[店舗伝票合計金額]
				 ,[店舗伝票外税対象金額]
				 ,[店舗伝票外税消費税金額]
				 ,[伝票合計金額]
				 ,[伝票外税対象金額]
				 ,[伝票外税消費税金額]
				 ,0 AS 伝票発行区分
				 ,@varSysDate AS 検品日時
				 ,[更新ﾌﾗｸﾞ]
				 ,[摘要設定]
				 ,[ﾕｰｻﾞID]
				 ,@varSysDate AS 更新日付
				 ,[返品元年月]
				 ,[旧税率ﾌﾗｸﾞ]
				 ,[店舗伝票外税対象金額_標準税率対象]
				 ,[店舗伝票外税対象金額_軽減税率対象]
				 ,[店舗伝票外税消費税金額_標準税率対象]
				 ,[店舗伝票外税消費税金額_軽減税率対象]
				 ,[伝票外税対象金額_標準税率対象]
				 ,[伝票外税対象金額_軽減税率対象]
				 ,[伝票外税消費税金額_標準税率対象]
				 ,[伝票外税消費税金額_軽減税率対象]
			 FROM [W_仕入伝票更新2019HF] AS HF WITH(NOLOCK)
			CROSS JOIN (SELECT COUNT(*) AS 明細件数
						  FROM [W_仕入伝票更新2019MF] WITH(NOLOCK)
						 WHERE [作成日時] = @createDateTime
						   AND [AspitID]  = @aspitId
					   ) AS TMP_明細件数
			WHERE [作成日時] = @createDateTime
			  AND [AspitID]  = @aspitId
		  ) AS WORK
		ON WORK.企業CD       = [S_入出荷予定伝票HF].[企業CD]
	   AND WORK.企業伝票番号 = [S_入出荷予定伝票HF].[企業伝票番号]
	  WHEN MATCHED THEN
		   UPDATE SET
				  [精算仕入日]                          = WORK.精算仕入日
				 ,[科目CD]                              = WORK.科目CD
				 ,[検品ﾌﾗｸﾞ]                            = WORK.検品ﾌﾗｸﾞ
				 ,[店舗伝票合計金額]                    = WORK.店舗伝票合計金額
				 ,[店舗伝票外税対象金額]                = WORK.店舗伝票外税対象金額
				 ,[店舗伝票外税消費税金額]              = WORK.店舗伝票外税消費税金額
				 ,[伝票合計金額]                        = WORK.伝票合計金額
				 ,[伝票外税対象金額]                    = WORK.伝票外税対象金額
				 ,[伝票外税消費税金額]                  = WORK.伝票外税消費税金額
				 ,[検品日時]                            = WORK.検品日時
				 ,[更新ﾌﾗｸﾞ]                            = CASE WHEN [S_入出荷予定伝票HF].[更新ﾌﾗｸﾞ] = 9 THEN 2 ELSE [S_入出荷予定伝票HF].[更新ﾌﾗｸﾞ] END
				 ,[ﾕｰｻﾞID]                              = WORK.ﾕｰｻﾞID
				 ,[更新日付]                            = WORK.更新日付
				 ,[返品元年月]                          = WORK.返品元年月
				 ,[旧税率ﾌﾗｸﾞ]                          = WORK.旧税率ﾌﾗｸﾞ
				 ,[店舗伝票外税対象金額_標準税率対象]   = WORK.店舗伝票外税対象金額_標準税率対象
				 ,[店舗伝票外税対象金額_軽減税率対象]   = WORK.店舗伝票外税対象金額_軽減税率対象
				 ,[店舗伝票外税消費税金額_標準税率対象] = WORK.店舗伝票外税消費税金額_標準税率対象
				 ,[店舗伝票外税消費税金額_軽減税率対象] = WORK.店舗伝票外税消費税金額_軽減税率対象
				 ,[伝票外税対象金額_標準税率対象]       = WORK.伝票外税対象金額_標準税率対象
				 ,[伝票外税対象金額_軽減税率対象]       = WORK.伝票外税対象金額_軽減税率対象
				 ,[伝票外税消費税金額_標準税率対象]     = WORK.伝票外税消費税金額_標準税率対象
				 ,[伝票外税消費税金額_軽減税率対象]     = WORK.伝票外税消費税金額_軽減税率対象
	  WHEN NOT MATCHED AND @isModify <> 1 THEN --伝票訂正時は対象データが存在しない場合、INSERTしない
		   INSERT (
				   [企業CD]
				  ,[企業伝票番号]
				  ,[元企業伝票番号]
				  ,[仕入先伝票番号]
				  ,[店舗CD]
				  ,[部門CD]
				  ,[仕入先CD]
				  ,[仕入先営業所CD]
				  ,[科目CD]
				  ,[発注日]
				  ,[仕入日]
				  ,[精算仕入日]
				  ,[検品区分]
				  ,[伝票区分]
				  ,[支払区分]
				  ,[出荷確定ﾌﾗｸﾞ]
				  ,[出荷修正ﾌﾗｸﾞ]
				  ,[明細件数]
				  ,[検品ﾌﾗｸﾞ]
				  ,[店舗伝票合計金額]
				  ,[店舗伝票外税対象金額]
				  ,[店舗伝票外税消費税金額]
				  ,[伝票合計金額]
				  ,[伝票外税対象金額]
				  ,[伝票外税消費税金額]
				  ,[伝票発行区分]
				  ,[検品日時]
				  ,[更新ﾌﾗｸﾞ]
				  ,[ﾕｰｻﾞID]
				  ,[更新日付]
				  ,[返品元年月]
				  ,[旧税率ﾌﾗｸﾞ]
				  ,[店舗伝票外税対象金額_標準税率対象]
				  ,[店舗伝票外税対象金額_軽減税率対象]
				  ,[店舗伝票外税消費税金額_標準税率対象]
				  ,[店舗伝票外税消費税金額_軽減税率対象]
				  ,[伝票外税対象金額_標準税率対象]
				  ,[伝票外税対象金額_軽減税率対象]
				  ,[伝票外税消費税金額_標準税率対象]
				  ,[伝票外税消費税金額_軽減税率対象]
				  )
		   VALUES (
				   WORK.企業CD
				  ,WORK.企業伝票番号
				  ,WORK.元企業伝票番号
				  ,WORK.仕入先伝票番号
				  ,WORK.店舗CD
				  ,WORK.部門CD
				  ,WORK.仕入先CD
				  ,WORK.仕入先営業所CD
				  ,WORK.科目CD
				  ,WORK.発注日
				  ,WORK.仕入日
				  ,WORK.精算仕入日
				  ,WORK.検品区分
				  ,WORK.伝票区分
				  ,WORK.支払区分
				  ,WORK.出荷確定ﾌﾗｸﾞ
				  ,WORK.出荷修正ﾌﾗｸﾞ
				  ,WORK.明細件数
				  ,WORK.検品ﾌﾗｸﾞ
				  ,WORK.店舗伝票合計金額
				  ,WORK.店舗伝票外税対象金額
				  ,WORK.店舗伝票外税消費税金額
				  ,WORK.伝票合計金額
				  ,WORK.伝票外税対象金額
				  ,WORK.伝票外税消費税金額
				  ,WORK.伝票発行区分
				  ,WORK.検品日時
				  ,WORK.更新ﾌﾗｸﾞ
				  ,WORK.ﾕｰｻﾞID
				  ,WORK.更新日付
				  ,WORK.返品元年月
				  ,WORK.旧税率ﾌﾗｸﾞ
				  ,WORK.店舗伝票外税対象金額_標準税率対象
				  ,WORK.店舗伝票外税対象金額_軽減税率対象
				  ,WORK.店舗伝票外税消費税金額_標準税率対象
				  ,WORK.店舗伝票外税消費税金額_軽減税率対象
				  ,WORK.伝票外税対象金額_標準税率対象
				  ,WORK.伝票外税対象金額_軽減税率対象
				  ,WORK.伝票外税消費税金額_標準税率対象
				  ,WORK.伝票外税消費税金額_軽減税率対象
				  );
	IF @@error <> 0 GOTO Error_RollBack
		
	SET @intError = 94			/* 実行番号のｾｯﾄ*/
	 MERGE INTO [S_入出荷予定伝票ｻﾌﾞHF] USING
		  (SELECT [企業CD]
				 ,[企業伝票番号]
				 ,[配送ﾊﾟﾀｰﾝCD]
				 ,[消費税率]
				 ,'' AS ﾋﾟｯｷﾝｸﾞ日
				 ,[伝票内税消費税金額]
				 ,[店舗伝票内税消費税金額]
				 ,[ﾕｰｻﾞID]
				 ,@varSysDate AS 更新日付
				 ,[消費税率_軽減]
				 ,[店舗伝票内税対象金額]
				 ,[店舗伝票内税対象金額_標準税率対象]
				 ,[店舗伝票内税対象金額_軽減税率対象]
				 ,[店舗伝票内税消費税金額_標準税率対象]
				 ,[店舗伝票内税消費税金額_軽減税率対象]
				 ,[伝票内税対象金額]
				 ,[伝票内税対象金額_標準税率対象]
				 ,[伝票内税対象金額_軽減税率対象]
				 ,[伝票内税消費税金額_標準税率対象]
				 ,[伝票内税消費税金額_軽減税率対象]
				 ,[伝票非課税対象金額]
				 ,[店舗伝票非課税対象金額]
			 FROM [W_仕入伝票更新2019HF] WITH(NOLOCK)
			WHERE [作成日時] = @createDateTime
			  AND [AspitID]  = @aspitId
		  ) AS WORK
		ON WORK.企業CD       = [S_入出荷予定伝票ｻﾌﾞHF].[企業CD]
	   AND WORK.企業伝票番号 = [S_入出荷予定伝票ｻﾌﾞHF].[企業伝票番号]
	  WHEN MATCHED THEN
		   UPDATE SET
				  [企業CD]                              = WORK.企業CD
				 ,[企業伝票番号]                        = WORK.企業伝票番号
				 ,[配送ﾊﾟﾀｰﾝCD]                         = WORK.配送ﾊﾟﾀｰﾝCD
				 ,[消費税率]                            = WORK.消費税率
				 ,[ﾋﾟｯｷﾝｸﾞ日]                           = WORK.ﾋﾟｯｷﾝｸﾞ日
				 ,[伝票内税消費税金額]                  = WORK.伝票内税消費税金額
				 ,[店舗伝票内税消費税金額]              = WORK.店舗伝票内税消費税金額
				 ,[ﾕｰｻﾞID]                              = WORK.ﾕｰｻﾞID
				 ,[更新日付]                            = WORK.更新日付
				 ,[消費税率_軽減]                       = WORK.消費税率_軽減
				 ,[店舗伝票内税対象金額]                = WORK.店舗伝票内税対象金額
				 ,[店舗伝票内税対象金額_標準税率対象]   = WORK.店舗伝票内税対象金額_標準税率対象
				 ,[店舗伝票内税対象金額_軽減税率対象]   = WORK.店舗伝票内税対象金額_軽減税率対象
				 ,[店舗伝票内税消費税金額_標準税率対象] = WORK.店舗伝票内税消費税金額_標準税率対象
				 ,[店舗伝票内税消費税金額_軽減税率対象] = WORK.店舗伝票内税消費税金額_軽減税率対象
				 ,[伝票内税対象金額]                    = WORK.伝票内税対象金額
				 ,[伝票内税対象金額_標準税率対象]       = WORK.伝票内税対象金額_標準税率対象
				 ,[伝票内税対象金額_軽減税率対象]       = WORK.伝票内税対象金額_軽減税率対象
				 ,[伝票内税消費税金額_標準税率対象]     = WORK.伝票内税消費税金額_標準税率対象
				 ,[伝票内税消費税金額_軽減税率対象]     = WORK.伝票内税消費税金額_軽減税率対象
				 ,[伝票非課税対象金額]                  = WORK.伝票非課税対象金額
				 ,[店舗伝票非課税対象金額]              = WORK.店舗伝票非課税対象金額
	  WHEN NOT MATCHED AND @isModify <> 1 THEN --伝票訂正時は対象データが存在しない場合、INSERTしない
		   INSERT (
				   [企業CD]
				  ,[企業伝票番号]
				  ,[配送ﾊﾟﾀｰﾝCD]
				  ,[消費税率]
				  ,[ﾋﾟｯｷﾝｸﾞ日]
				  ,[伝票内税消費税金額]
				  ,[店舗伝票内税消費税金額]
				  ,[ﾕｰｻﾞID]
				  ,[更新日付]
				  ,[消費税率_軽減]
				  ,[店舗伝票内税対象金額]
				  ,[店舗伝票内税対象金額_標準税率対象]
				  ,[店舗伝票内税対象金額_軽減税率対象]
				  ,[店舗伝票内税消費税金額_標準税率対象]
				  ,[店舗伝票内税消費税金額_軽減税率対象]
				  ,[伝票内税対象金額]
				  ,[伝票内税対象金額_標準税率対象]
				  ,[伝票内税対象金額_軽減税率対象]
				  ,[伝票内税消費税金額_標準税率対象]
				  ,[伝票内税消費税金額_軽減税率対象]
				  ,[伝票非課税対象金額]
				  ,[店舗伝票非課税対象金額]
				  )
		   VALUES (
				   WORK.企業CD
				  ,WORK.企業伝票番号
				  ,WORK.配送ﾊﾟﾀｰﾝCD
				  ,WORK.消費税率
				  ,WORK.ﾋﾟｯｷﾝｸﾞ日
				  ,WORK.伝票内税消費税金額
				  ,WORK.店舗伝票内税消費税金額
				  ,WORK.ﾕｰｻﾞID
				  ,WORK.更新日付
				  ,WORK.消費税率_軽減
				  ,WORK.店舗伝票内税対象金額
				  ,WORK.店舗伝票内税対象金額_標準税率対象
				  ,WORK.店舗伝票内税対象金額_軽減税率対象
				  ,WORK.店舗伝票内税消費税金額_標準税率対象
				  ,WORK.店舗伝票内税消費税金額_軽減税率対象
				  ,WORK.伝票内税対象金額
				  ,WORK.伝票内税対象金額_標準税率対象
				  ,WORK.伝票内税対象金額_軽減税率対象
				  ,WORK.伝票内税消費税金額_標準税率対象
				  ,WORK.伝票内税消費税金額_軽減税率対象
				  ,WORK.伝票非課税対象金額
				  ,WORK.店舗伝票非課税対象金額
				  );
	IF @@error <> 0 GOTO Error_RollBack
						
	--------------------------------------------------------------------------------
	--
	-- ■ [S_入出荷予定伝票MF]、[S_入出荷予定伝票ｻﾌﾞMF] の登録/更新
	-- ※ 出荷数量をもとに未出荷一覧では出荷確定処理が行われるため、
	--    出荷数量に仕入数量と同じ値をセット
	--
	--------------------------------------------------------------------------------
			
	SET @intError = 84			/* 実行番号のｾｯﾄ*/
		MERGE INTO [S_入出荷予定伝票MF] USING
			(SELECT [企業CD]
				   ,[企業伝票番号]
				   ,[行番号]
				   ,[企業食材CD]
				   ,[業者食材CD]
				   ,[発注数量]
				   ,[仕入数量] AS 出荷数量
				   ,[仕入数量]
				   ,[店舗仕入単価]
				   ,[店舗仕入金額]
				   ,[仕入単価]
				   ,[仕入金額]
				   ,[摘要CD]
				   ,[摘要文言]
				   ,[ﾕｰｻﾞID]
				   ,@varSysDate AS 更新日付
				   ,[消費税区分]
				   ,[消費税率区分]
				   ,[税抜単価]
				   ,[店舗税抜単価]
				   ,[単価消費税]
				   ,[店舗単価消費税]
				   ,0 AS 明細出荷確定ﾌﾗｸﾞ
			   FROM [W_仕入伝票更新2019MF] WITH(NOLOCK)
			  WHERE [作成日時] = @createDateTime
				AND [AspitID]  = @aspitId
			) AS WORK
			ON WORK.企業CD       = [S_入出荷予定伝票MF].[企業CD]
		   AND WORK.企業伝票番号 = [S_入出荷予定伝票MF].[企業伝票番号]
		   AND WORK.行番号       = [S_入出荷予定伝票MF].[行番号]
		WHEN MATCHED THEN
			UPDATE SET
		 			[出荷数量]         = WORK.仕入数量
		 		   ,[仕入数量]         = WORK.仕入数量
				   ,[店舗仕入単価]     = WORK.店舗仕入単価
				   ,[店舗仕入金額]     = WORK.店舗仕入金額
				   ,[仕入単価]         = WORK.仕入単価
				   ,[仕入金額]         = WORK.仕入金額
				   ,[ﾕｰｻﾞID]           = WORK.ﾕｰｻﾞID
				   ,[更新日付]         = WORK.更新日付
				   ,[消費税区分]       = WORK.消費税区分
				   ,[消費税率区分]     = WORK.消費税率区分
				   ,[税抜単価]         = WORK.税抜単価
				   ,[店舗税抜単価]     = WORK.店舗税抜単価
				   ,[単価消費税]       = WORK.単価消費税
				   ,[店舗単価消費税]   = WORK.店舗単価消費税
				   ,[明細出荷確定ﾌﾗｸﾞ] = WORK.明細出荷確定ﾌﾗｸﾞ
		WHEN NOT MATCHED AND @isModify <> 1 THEN --伝票訂正時は対象データが存在しない場合、INSERTしない
			INSERT (
					[企業CD]
				   ,[企業伝票番号]
				   ,[行番号]
				   ,[企業食材CD]
				   ,[業者食材CD]
				   ,[発注数量]
				   ,[出荷数量]
				   ,[仕入数量]
				   ,[店舗仕入単価]
				   ,[店舗仕入金額]
				   ,[仕入単価]
				   ,[仕入金額]
				   ,[摘要CD]
				   ,[摘要文言]
				   ,[ﾕｰｻﾞID]
				   ,[更新日付]
				   ,[消費税区分]
				   ,[消費税率区分]
				   ,[税抜単価]
				   ,[店舗税抜単価]
				   ,[単価消費税]
				   ,[店舗単価消費税]
				   ,[明細出荷確定ﾌﾗｸﾞ]
				   )
			VALUES (
					WORK.企業CD
				   ,WORK.企業伝票番号
				   ,WORK.行番号
				   ,WORK.企業食材CD
				   ,WORK.業者食材CD
				   ,WORK.発注数量
				   ,WORK.出荷数量
				   ,WORK.仕入数量
				   ,WORK.店舗仕入単価
				   ,WORK.店舗仕入金額
				   ,WORK.仕入単価
				   ,WORK.仕入金額
				   ,WORK.摘要CD
				   ,WORK.摘要文言
				   ,WORK.ﾕｰｻﾞID
				   ,WORK.更新日付
				   ,WORK.消費税区分
				   ,WORK.消費税率区分
				   ,WORK.税抜単価
				   ,WORK.店舗税抜単価
				   ,WORK.単価消費税
				   ,WORK.店舗単価消費税
				   ,WORK.明細出荷確定ﾌﾗｸﾞ
				   );
	IF @@error <> 0 GOTO Error_RollBack

	/* (ｻﾌﾞMFの登録/更新は ｿﾌﾒﾘ使用 または 使用日利用 または 小分け入力利用 の場合のみ) */
	IF @intSoftomFlg = 1 OR @intUsingDayFlg <> 0 OR @intKowakeNyuryokuRiyouFlg <> 0
	BEGIN	
		SET @intError = 114			/* 実行番号のｾｯﾄ*/
		MERGE INTO [S_入出荷予定伝票ｻﾌﾞMF] USING
			(SELECT [企業CD]
				   ,[企業伝票番号]
				   ,[行番号]
				   ,0 AS 検品ﾁｪｯｸﾌﾗｸﾞ
				   ,0 AS 発注書兼納品書番号
				   ,[実施日]
				   ,[食種名]
				   ,[提供時間CD]
				   ,[料理名]
				   ,'' AS 発注者
				   ,'' AS 責任者
				   ,[小分け行番号]
				   ,[ﾕｰｻﾞID]
				   ,@varSysDate AS 更新日付
			   FROM [W_仕入伝票更新2019MF] WITH(NOLOCK)
			  WHERE [作成日時] = @createDateTime
				AND [AspitID]  = @aspitId
			) AS WORK
			ON WORK.企業CD       = [S_入出荷予定伝票ｻﾌﾞMF].[企業CD]
		   AND WORK.企業伝票番号 = [S_入出荷予定伝票ｻﾌﾞMF].[企業伝票番号]
		   AND WORK.行番号       = [S_入出荷予定伝票ｻﾌﾞMF].[行番号]
		WHEN MATCHED THEN
			UPDATE SET
					[実施日]   = WORK.実施日
				   ,[ﾕｰｻﾞID]   = WORK.ﾕｰｻﾞID
				   ,[更新日付] = WORK.更新日付
		WHEN NOT MATCHED AND @isModify <> 1 THEN --伝票訂正時は対象データが存在しない場合、INSERTしない
			INSERT (
					[企業CD]
				   ,[企業伝票番号]
				   ,[行番号]
				   ,[検品ﾁｪｯｸﾌﾗｸﾞ]
				   ,[発注書兼納品書番号]
				   ,[実施日]
				   ,[食種名]
				   ,[提供時間CD]
				   ,[料理名]
				   ,[発注者]
				   ,[責任者]
				   ,[小分け行番号]
				   ,[ﾕｰｻﾞID]
				   ,[更新日付]
				   )
			VALUES (
					WORK.企業CD
				   ,WORK.企業伝票番号
				   ,WORK.行番号
				   ,WORK.検品ﾁｪｯｸﾌﾗｸﾞ
				   ,WORK.発注書兼納品書番号
				   ,WORK.実施日
				   ,WORK.食種名
				   ,WORK.提供時間CD
				   ,WORK.料理名
				   ,WORK.発注者
				   ,WORK.責任者
				   ,WORK.小分け行番号
				   ,WORK.ﾕｰｻﾞID
				   ,WORK.更新日付
				   );
		IF @@error <> 0 GOTO Error_RollBack
	END
END
ELSE	/* 出荷確定済の場合、検品ﾌﾗｸﾞ、検品日時、ﾕｰｻﾞIDのみ更新 */
BEGIN
	UPDATE [S_入出荷予定伝票HF]
	   SET [検品ﾌﾗｸﾞ] = 1
	      ,[検品日時] = @varSysDate
		  ,[ﾕｰｻﾞID]   = [W_仕入伝票更新2019HF].[ﾕｰｻﾞID]
      FROM [S_入出荷予定伝票HF]
	 INNER JOIN [W_仕入伝票更新2019HF] WITH(NOLOCK)
	    ON [W_仕入伝票更新2019HF].[企業CD]       = [S_入出荷予定伝票HF].[企業CD]
	   AND [W_仕入伝票更新2019HF].[企業伝票番号] = [S_入出荷予定伝票HF].[企業伝票番号]
     WHERE [W_仕入伝票更新2019HF].[作成日時] = @createDateTime
       AND [W_仕入伝票更新2019HF].[AspitID]  = @aspitId
END

--------------------------------------------------------------------------------
--
-- ■ [M_在庫ｺﾝﾄﾛｰﾙ] が存在する場合、在庫調整(追加) を行う
--
--------------------------------------------------------------------------------

IF @intZaikoFlg = 1
BEGIN
	/* 在庫調整(追加) */
	DECLARE csrKoushinSyokuzai CURSOR FOR 
	SELECT
		 S_仕入伝票HF.企業CD
		,S_仕入伝票HF.店舗CD
		,S_仕入伝票HF.部門CD
		,S_仕入伝票MF.企業食材CD
		,仕入数量
		,店舗仕入金額
		,仕入金額
		,S_仕入伝票MF.店舗仕入単価
		,S_仕入伝票MF.仕入単価
		,S_仕入伝票HF.精算仕入日
		,S_仕入伝票HF.伝票区分
		,M_科目.経費区分
	FROM
		S_仕入伝票MF 
	INNER JOIN
		S_仕入伝票HF
	ON
		S_仕入伝票MF.企業CD = S_仕入伝票HF.企業CD
	AND S_仕入伝票MF.企業伝票番号 = S_仕入伝票HF.企業伝票番号
	LEFT JOIN
		M_在庫ｺﾝﾄﾛｰﾙ
	ON
		S_仕入伝票HF.企業CD=M_在庫ｺﾝﾄﾛｰﾙ.企業CD
	LEFT JOIN
		M_科目
	ON
		S_仕入伝票HF.企業CD=M_科目.企業CD
	AND S_仕入伝票HF.科目CD=M_科目.科目CD
	WHERE
		S_仕入伝票HF.企業CD = @kigyoCode
	AND S_仕入伝票HF.企業伝票番号 = @denpyoNumber
	ORDER BY
		 S_仕入伝票HF.企業CD
		,S_仕入伝票HF.店舗CD
		,S_仕入伝票HF.部門CD
		,S_仕入伝票HF.精算仕入日
		,S_仕入伝票MF.企業食材CD
	
	/* カーソルのオープン */
	OPEN csrKoushinSyokuzai	
	
	/* レコードデータの読込み */
	FETCH NEXT FROM csrKoushinSyokuzai 
	      INTO @vcrKigyo,
			   @vcrTenpo,
			   @vcrBumon,
			   @vcrSyokuzaiCd,
			   @vcrSu,
			   @vcrTenpoKin,
			   @vcrHonbuKin,
			   @vcrTenpoTan,
			   @vcrHonbuTan,
			   @vcrDate,
			   @vcrKbn,
			   @vcrKeihiKbn
	
	/* 対象食材がある場合のみ処理 */
	IF @@FETCH_STATUS <> -1 
	BEGIN
		/* 取得件数分繰り返す */
		WHILE @@FETCH_STATUS <> -1
		BEGIN
			/* 返品伝票については、仕入数量・店舗仕入金額・仕入金額の符号を逆転させる */
			IF @vcrKbn = 1
			BEGIN
				SET @vcrSu = -1 * @vcrSu
				SET @vcrTenpoKin = -1 * @vcrTenpoKin
				SET @vcrHonbuKin = -1 * @vcrHonbuKin
			END
			
			/* 経費区分在庫計上区分=0（計上しない）の場合、経費科目は数量・金額を更新しない */
			IF @vcrKeihiKeijoKbn = 0 and @vcrKeihiKbn = 1
			BEGIN
				SET @vcrSu = 0
				SET @vcrTenpoKin = 0
				SET @vcrHonbuKin = 0
			END
			
			/* 在庫ﾌｧｲﾙ存在ﾁｪｯｸ */
			SET @intWork_Z = 0
			SET @vcrDateShime = 0
			SELECT
				 @intWork_Z = COUNT(*)
				,@vcrDateShime = MAX(年月)
				,@vcrTouLastShiireDate = ISNULL(MAX(当月末最終仕入日), '')
				,@vcrYokuLastShiireDate = ISNULL(MAX(翌月末最終仕入日), '')
			FROM
				G_在庫F
			WHERE
				企業CD = @vcrKigyo
			AND 店舗CD = @vcrTenpo
			AND 部門CD = @vcrBumon
			AND 企業食材CD = @vcrSyokuzaiCd
			
			IF @ShimeNengetsu IS NULL OR @ShimeNengetsu = ''
			BEGIN
				/* 在庫締年月が存在しない場合 */
			    IF @intWork_Z = 0
					/* 在庫ファイルが存在しない場合はシステム日付-1ヶ月を使用する */
				    SET @vcrDateShime = CONVERT(varchar(7),dbo.fn_GetGetsudo(REPLACE(CONVERT(varchar(10),DateAdd(m,-1,GETDATE()),120),'-','/'),@intKessan,@intGetudoFlg))
			END
			ELSE
			BEGIN
				/* 在庫締年月が存在する場合 */
			    IF @intWork_Z = 0
				    /* 在庫ファイルが存在しない場合は在庫締年月+1ヶ月を使用する */
				    SET @vcrDateShime = REPLACE(CONVERT(varchar(7),DateAdd(m,1,CONVERT(datetime,@ShimeNengetsu + '/01')),120),'-','/')
			END
			
			/* 対象月判定 */
			IF dbo.fn_GetGetsudo(@vcrDate,@intKessan,@intGetudoFlg) = @vcrDateShime 
				SET @TsukiKbn = 0		/* 当月 */
			ELSE
				IF dbo.fn_GetGetsudo(@vcrDate,@intKessan,@intGetudoFlg) = REPLACE(CONVERT(varchar(7),DateAdd(m,1,CONVERT(datetime,@vcrDateShime + '/01')),120),'-','/') 
					SET @TsukiKbn = 1	/* 翌月 */
				ELSE
					BEGIN
						SET @intError =  CONVERT(int,'4' + SUBSTRING(@vcrDateShime,1,4) + SUBSTRING(@vcrDateShime,6,2))		/* 前々月の締処理が行われていない */
						GOTO Error_RollBack
					END
			IF @vcrDate_Prev <> ''
			BEGIN
				IF dbo.fn_GetGetsudo(@vcrDate_Prev,@intKessan,@intGetudoFlg) = @vcrDateShime 
					SET @TsukiKbn_Prev = 0	/* 当月 */
				ELSE
					SET @TsukiKbn_Prev = 1	/* 翌月 */
			END
			
			/* 在庫F登録・更新 */
			IF @intWork_Z = 0
			BEGIN
				IF @vcrSu <> 0
				BEGIN
					/* 在庫ファイルが存在しない場合、仕入数量≠０ならば、G_在庫Fへ登録 */
					INSERT INTO G_在庫F
					(
						 企業CD
						,店舗CD
						,部門CD
						,企業食材CD
						,年月
						,当月仕入入庫数
						,当月仕入入庫金額
						,翌月仕入入庫数
						,翌月仕入入庫金額
						,現在庫数
						,現在庫金額
						,現移動平均単価
						,当月末最終仕入日
						,当月末本部最終仕入単価
						,当月末最終仕入単価
						,当月本部仕入入庫金額
						,翌月末最終仕入日
						,翌月末本部最終仕入単価
						,翌月末最終仕入単価
						,翌月本部仕入入庫金額
						,ﾕｰｻﾞID
						,更新日付
					)
					VALUES
					(
						 @vcrKigyo
						,@vcrTenpo
						,@vcrBumon
						,@vcrSyokuzaiCd
						,@vcrDateShime
						,CASE WHEN @TsukiKbn = 0 THEN @vcrSu ELSE 0 END
						,CASE WHEN @TsukiKbn = 0 THEN @vcrTenpoKin ELSE 0 END
						,CASE WHEN @TsukiKbn = 1 THEN @vcrSu ELSE 0 END
						,CASE WHEN @TsukiKbn = 1 THEN @vcrTenpoKin ELSE 0 END
						,@vcrSu
						,@vcrTenpoKin
						,ROUND((CASE WHEN @vcrSu = 0 THEN 0 ELSE @vcrTenpoKin / @vcrSu END), 2)
						,CASE WHEN @TsukiKbn = 0 THEN @vcrDate ELSE NULL END
						,@vcrHonbuTan
						,@vcrTenpoTan
						,CASE WHEN @TsukiKbn = 0 THEN @vcrHonbuKin ELSE 0 END
						,@vcrDate
						,@vcrHonbuTan
						,@vcrTenpoTan
						,CASE WHEN @TsukiKbn = 1 THEN @vcrHonbuKin ELSE 0 END
						,@userID
						,@varSysDate
					)
				END
			END
			ELSE
			BEGIN
				/* 最新棚卸日の取得 */
				SET @vcrDateTana_Saishin = '0000/00/00'
				SELECT
					@vcrDateTana_Saishin = ISNULL(MAX(年月日),'0000/00/00')
				FROM
					G_棚卸F
				WHERE
					企業CD = @vcrKigyo
				AND 店舗CD = @vcrTenpo
				AND 部門CD = @vcrBumon
				AND 企業食材CD = @vcrSyokuzaiCd
				
				/* 処理対象期間の取得 */
				SELECT
					 @vcrGetsudo_From = 開始日
					,@vcrGetsudo_To = 終了日
				FROM
					dbo.fn_GetGetsudoHanni(@vcrDateShime,@intKessan,@intGetudoFlg)
				
				/* 処理対象月最新棚卸日の取得 */
				SET @vcrDateTana = '0000/00/00'
				SELECT
					@vcrDateTana = ISNULL(MAX(年月日),'0000/00/00')
				FROM
					G_棚卸F
				WHERE
					企業CD = @vcrKigyo
				AND 店舗CD = @vcrTenpo
				AND 部門CD = @vcrBumon
				AND 企業食材CD = @vcrSyokuzaiCd
				AND 年月日 BETWEEN @vcrGetsudo_From AND @vcrGetsudo_To
				
				/* 在庫F更新前判定・最終仕入更新区分 (0:更新なし、1:今回データで更新、2:既存仕入伝票データで更新) */
				SET @intUpdateTypeOfLastShiire = dbo.fn_GetUpdateTypeOfLastShiire(@vcrKbn, @vcrSu, @vcrDate, @vcrDate_Prev, @TsukiKbn, @TsukiKbn_Prev, @vcrTouLastShiireDate, @vcrYokuLastShiireDate)
				
				IF NOT(@intUpdateTypeOfLastShiire = 0 AND @vcrSu = 0)
				BEGIN
					/* 在庫F更新（今回登録金額を加算） */
					UPDATE G_在庫F SET
						当月仕入入庫数		 = 当月仕入入庫数		 + CASE WHEN @TsukiKbn = 0 THEN @vcrSu ELSE 0 END,
						当月仕入入庫金額	 = 当月仕入入庫金額		 + CASE WHEN @TsukiKbn = 0 THEN @vcrTenpoKin ELSE 0 END,
						当月本部仕入入庫金額 = 当月本部仕入入庫金額	 + CASE WHEN @TsukiKbn = 0 THEN @vcrHonbuKin ELSE 0 END,
						翌月仕入入庫数		 = 翌月仕入入庫数		 + CASE WHEN @TsukiKbn = 1 THEN @vcrSu ELSE 0 END,
						翌月仕入入庫金額	 = 翌月仕入入庫金額		 + CASE WHEN @TsukiKbn = 1 THEN @vcrTenpoKin ELSE 0 END,
						翌月本部仕入入庫金額 = 翌月本部仕入入庫金額	 + CASE WHEN @TsukiKbn = 1 THEN @vcrHonbuKin ELSE 0 END,
						現在庫数			 = 現在庫数				 + CASE WHEN @vcrDate > @vcrDateTana_Saishin THEN @vcrSu ELSE 0 END, 
						現在庫金額			 = 現在庫金額			 + CASE WHEN @vcrDate > @vcrDateTana_Saishin THEN @vcrTenpoKin ELSE 0 END,
						現移動平均単価		 =  ROUND((CASE WHEN (現在庫数 + CASE WHEN @vcrDate > @vcrDateTana_Saishin THEN @vcrSu ELSE 0 END) = 0
													   THEN 0
													   ELSE (現在庫金額 + CASE WHEN @vcrDate > @vcrDateTana_Saishin THEN @vcrTenpoKin ELSE 0 END)
													        / (現在庫数 + CASE WHEN @vcrDate > @vcrDateTana_Saishin THEN @vcrSu ELSE 0 END)
													   END
													  ),2),
						当月棚卸出庫数		 = 当月棚卸出庫数		 + CASE WHEN @vcrDate <= @vcrDateTana AND @TsukiKbn = 0 THEN @vcrSu ELSE 0 END,
						当月棚卸出庫金額	 = 当月棚卸出庫金額		 + CASE WHEN @vcrDate <= @vcrDateTana AND @TsukiKbn = 0 THEN @vcrTenpoKin ELSE 0 END,
						翌月棚卸出庫数		 = 翌月棚卸出庫数		 + CASE WHEN @vcrDate <= @vcrDateTana_Saishin AND ((@TsukiKbn = 1) OR (@TsukiKbn = 0 AND '0000/00/00' = @vcrDateTana))
																	   THEN @vcrSu
																	   ELSE 0
																	   END,
						翌月棚卸出庫金額	 = 翌月棚卸出庫金額		 + CASE WHEN @vcrDate <= @vcrDateTana_Saishin AND ((@TsukiKbn = 1) OR (@TsukiKbn = 0 AND '0000/00/00' = @vcrDateTana))
																	   THEN @vcrTenpoKin
																	   ELSE 0
																	   END,
						当月末最終仕入日
							  = CASE WHEN @intUpdateTypeOfLastShiire = 1 AND @TsukiKbn = 0
								THEN CASE WHEN (CASE WHEN 当月末最終仕入日 IS NULL THEN '' ELSE 当月末最終仕入日 END) <= @vcrDate THEN @vcrDate ELSE 当月末最終仕入日 END
								ELSE 当月末最終仕入日
								END,
						当月末本部最終仕入単価
							  = CASE WHEN @intUpdateTypeOfLastShiire = 1 AND @TsukiKbn = 0
								THEN CASE WHEN (CASE WHEN 当月末最終仕入日 IS NULL THEN '' ELSE 当月末最終仕入日 END) <= @vcrDate THEN @vcrHonbuTan ELSE 当月末本部最終仕入単価 END
								ELSE 当月末本部最終仕入単価
								END,
						当月末最終仕入単価
							  = CASE WHEN @intUpdateTypeOfLastShiire = 1 AND @TsukiKbn = 0
								THEN CASE WHEN (CASE WHEN 当月末最終仕入日 IS NULL THEN '' ELSE 当月末最終仕入日 END) <= @vcrDate THEN @vcrTenpoTan ELSE 当月末最終仕入単価 END
								ELSE 当月末最終仕入単価
								END,
						翌月末最終仕入日
							  = CASE WHEN @intUpdateTypeOfLastShiire = 1 AND (CASE WHEN 翌月末最終仕入日 IS NULL THEN '' ELSE 翌月末最終仕入日 END) <= @vcrDate
								THEN @vcrDate
								ELSE 翌月末最終仕入日
								END,
						翌月末本部最終仕入単価
							  = CASE WHEN @intUpdateTypeOfLastShiire = 1 AND (CASE WHEN 翌月末最終仕入日 IS NULL THEN '' ELSE 翌月末最終仕入日 END) <= @vcrDate
								THEN @vcrHonbuTan
								ELSE 翌月末本部最終仕入単価
								END,
						翌月末最終仕入単価
							  = CASE WHEN @intUpdateTypeOfLastShiire = 1 AND (CASE WHEN 翌月末最終仕入日 IS NULL THEN '' ELSE 翌月末最終仕入日 END) <= @vcrDate
								THEN @vcrTenpoTan
								ELSE 翌月末最終仕入単価
								END,
						ﾕｰｻﾞID = @UserID,
						更新日付 = @varSysDate
					WHERE
						企業CD = @vcrKigyo
					AND 店舗CD = @vcrTenpo
					AND 部門CD = @vcrBumon
					AND 企業食材CD = @vcrSyokuzaiCd
					
					IF @@error <> 0 GOTO Error_RollBack
				END
				
				IF @intUpdateTypeOfLastShiire = 2
				BEGIN
					/* 既存仕入伝票データで最終仕入を更新 */
					SET @vcrTouLastShiireDate = NULL
					SET @vcrTouLastHonbuTanka = NULL
					SET @vcrTouLastTenpoTanka = NULL
					SET @vcrYokuLastShiireDate = NULL
					SET @vcrYokuLastHonbuTanka = NULL
					SET @vcrYokuLastTenpoTanka = NULL
					
					/* 当月最終仕入情報取得 */
					SELECT TOP 1
						 @vcrTouLastShiireDate = [S_仕入伝票HF].[精算仕入日]
						,@vcrTouLastHonbuTanka = [S_仕入伝票MF].[仕入単価]
						,@vcrTouLastTenpoTanka = [S_仕入伝票MF].[店舗仕入単価]
					FROM
						[S_仕入伝票HF]
					INNER JOIN
						[S_仕入伝票MF]
					ON
						[S_仕入伝票MF].[企業CD] = [S_仕入伝票HF].[企業CD]
					AND [S_仕入伝票MF].[企業伝票番号] = [S_仕入伝票HF].[企業伝票番号]
					WHERE
						[S_仕入伝票HF].[企業CD] = @vcrKigyo
					AND [S_仕入伝票HF].[店舗CD] = @vcrTenpo
					AND ([S_仕入伝票HF].[部門CD] = @vcrBumon OR @vcrTankaKbnS = 1)
					AND [S_仕入伝票MF].[企業食材CD] = @vcrSyokuzaiCd
					AND [S_仕入伝票MF].[仕入数量] > 0
					AND [S_仕入伝票HF].[伝票区分] = 0
					AND [S_仕入伝票HF].[精算仕入日] BETWEEN @vcrGetsudo_From AND @vcrGetsudo_To
					ORDER BY
						 [S_仕入伝票HF].[精算仕入日] DESC
						,[S_仕入伝票HF].[更新日付] DESC
					
					/* 翌月範囲 */
					SELECT
						 @vcrGetsudoNext_From = 開始日
						,@vcrGetsudoNext_To = 終了日
					FROM
						dbo.fn_GetGetsudoHanni(CONVERT(VARCHAR(7), DATEADD(m,1,CONVERT(datetime,@vcrDateShime + '/01')), 111),@intKessan,@intGetudoFlg)
					
					/* 当月～翌月最終仕入情報取得 */
					SELECT TOP 1
						 @vcrYokuLastShiireDate = [S_仕入伝票HF].[精算仕入日]
						,@vcrYokuLastHonbuTanka = [S_仕入伝票MF].[仕入単価]
						,@vcrYokuLastTenpoTanka = [S_仕入伝票MF].[店舗仕入単価]
					FROM
						[S_仕入伝票HF]
					INNER JOIN
						[S_仕入伝票MF]
					ON
						[S_仕入伝票MF].[企業CD] = [S_仕入伝票HF].[企業CD]
					AND [S_仕入伝票MF].[企業伝票番号] = [S_仕入伝票HF].[企業伝票番号]
					WHERE
						[S_仕入伝票HF].[企業CD] = @vcrKigyo
					AND [S_仕入伝票HF].[店舗CD] = @vcrTenpo
					AND ([S_仕入伝票HF].[部門CD] = @vcrBumon OR @vcrTankaKbnS = 1)
					AND [S_仕入伝票MF].[企業食材CD] = @vcrSyokuzaiCd
					AND [S_仕入伝票MF].[仕入数量] > 0
					AND [S_仕入伝票HF].[伝票区分] = 0
					AND [S_仕入伝票HF].[精算仕入日] BETWEEN @vcrGetsudo_From AND @vcrGetsudoNext_To
					ORDER BY
						 [S_仕入伝票HF].[精算仕入日] DESC
						,[S_仕入伝票HF].[更新日付] DESC
					
					/* 在庫F更新（最終仕入） */
					UPDATE G_在庫F SET
						 当月末最終仕入日		= @vcrTouLastShiireDate
						,当月末本部最終仕入単価	= ISNULL(@vcrTouLastHonbuTanka, 前月末本部最終仕入単価)
						,当月末最終仕入単価		= ISNULL(@vcrTouLastTenpoTanka, 前月末最終仕入単価)
						,翌月末最終仕入日		= @vcrYokuLastShiireDate
						,翌月末本部最終仕入単価	= ISNULL(@vcrYokuLastHonbuTanka, 前月末本部最終仕入単価)
						,翌月末最終仕入単価		= ISNULL(@vcrYokuLastTenpoTanka, 前月末最終仕入単価)
						,ﾕｰｻﾞID = @UserID
						,更新日付 = @varSysDate
					WHERE
						企業CD = @vcrKigyo
					AND 店舗CD = @vcrTenpo
					AND (部門CD = @vcrBumon OR @vcrTankaKbnS = 1)
					AND 企業食材CD = @vcrSyokuzaiCd
				END
			END
			
			IF @@error <> 0 GOTO Error_RollBack
			
			IF @vcrTankaKbnS = 1 AND ((@intWork_Z = 0 AND @vcrSu <> 0) OR @intUpdateTypeOfLastShiire = 1)
			BEGIN
				/* 単価計算区分2=1（店舗単位）の場合、他部門の最終仕入単価情報を更新 */
				UPDATE G_在庫F SET
					当月末最終仕入日
						  = CASE WHEN @TsukiKbn = 0
							THEN CASE WHEN (CASE WHEN 当月末最終仕入日 IS NULL THEN '' ELSE 当月末最終仕入日 END) <= @vcrDate THEN @vcrDate ELSE 当月末最終仕入日 END
							ELSE 当月末最終仕入日
							END,
					当月末本部最終仕入単価
						  = CASE WHEN @TsukiKbn = 0
							THEN CASE WHEN (CASE WHEN 当月末最終仕入日 IS NULL THEN '' ELSE 当月末最終仕入日 END) <= @vcrDate THEN @vcrHonbuTan ELSE 当月末本部最終仕入単価 END
							ELSE 当月末本部最終仕入単価
							END,
					当月末最終仕入単価
						  = CASE WHEN  @TsukiKbn = 0
							THEN CASE WHEN (CASE WHEN 当月末最終仕入日 IS NULL THEN '' ELSE 当月末最終仕入日 END) <= @vcrDate THEN @vcrTenpoTan ELSE 当月末最終仕入単価 END
							ELSE 当月末最終仕入単価
							END,
					翌月末最終仕入日
						  = CASE WHEN (CASE WHEN 翌月末最終仕入日 IS NULL THEN '' ELSE 翌月末最終仕入日 END) <= @vcrDate
							THEN @vcrDate
							ELSE 翌月末最終仕入日
							END,
					翌月末本部最終仕入単価
						  = CASE WHEN (CASE WHEN 翌月末最終仕入日 IS NULL THEN '' ELSE 翌月末最終仕入日 END) <= @vcrDate
							THEN @vcrHonbuTan
							ELSE 翌月末本部最終仕入単価
							END,
					翌月末最終仕入単価
						  = CASE WHEN (CASE WHEN 翌月末最終仕入日 IS NULL THEN '' ELSE 翌月末最終仕入日 END) <= @vcrDate
							THEN @vcrTenpoTan
							ELSE 翌月末最終仕入単価
							END,
					ﾕｰｻﾞID = @UserID,
					更新日付 = @varSysDate
				WHERE
					企業CD = @vcrKigyo
				AND 店舗CD = @vcrTenpo
				AND 部門CD <> @vcrBumon
				AND 企業食材CD = @vcrSyokuzaiCd
				
				IF @@error <> 0 GOTO Error_RollBack
			END
			
			/* レコードデータの読込み */
			FETCH NEXT FROM csrKoushinSyokuzai 
			      INTO @vcrKigyo,
					   @vcrTenpo,
					   @vcrBumon,
					   @vcrSyokuzaiCd,
					   @vcrSu,
					   @vcrTenpoKin,
					   @vcrHonbuKin,
					   @vcrTenpoTan,
					   @vcrHonbuTan,
					   @vcrDate,
					   @vcrKbn,
					   @vcrKeihiKbn
		END
	END
	
	/* カーソルを閉じる */
	Close csrKoushinSyokuzai
		
	/* カーソルを削除 */
	DEALLOCATE csrKoushinSyokuzai
END

--------------------------------------------------------------------------------
--
-- ■S_履歴_電子帳簿データHF/MF_納品明細書_企業を登録
-- ■S_電子帳簿データHF/MF_納品明細書_企業を更新
--
--------------------------------------------------------------------------------
SET @intError = -1
DECLARE csrKoushinDenpyo CURSOR FOR 
	SELECT HF.[企業伝票番号]
	FROM [W_仕入伝票更新2019HF] AS HF WITH(NOLOCK)
	WHERE HF.[作成日時] = @createDateTime
	   AND HF.[AspitID]  = @aspitId
	
	/* カーソルのオープン */
	OPEN csrKoushinDenpyo	
	
	/* レコードデータの読込み */
	FETCH NEXT FROM csrKoushinDenpyo 
	      INTO @vcrDenpyoNumber
			   
	/* 取得件数分繰り返す */
	WHILE @@FETCH_STATUS <> -1
	BEGIN
		IF EXISTS(
			SELECT
				* 
			FROM
				S_仕入伝票HF 
				INNER JOIN S_仕入伝票ｻﾌﾞHF 
					ON S_仕入伝票HF.企業CD = S_仕入伝票ｻﾌﾞHF.企業CD 
					AND S_仕入伝票HF.企業伝票番号 = S_仕入伝票ｻﾌﾞHF.企業伝票番号 
				INNER JOIN S_電子帳簿データHF_納品明細書_企業 
					ON S_仕入伝票HF.企業CD = S_電子帳簿データHF_納品明細書_企業.企業CD 
					AND S_仕入伝票HF.企業伝票番号 = S_電子帳簿データHF_納品明細書_企業.企業伝票番号 
				LEFT JOIN S_仕入伝票MF 
					ON S_仕入伝票HF.企業CD = S_仕入伝票MF.企業CD 
					AND S_仕入伝票HF.企業伝票番号 = S_仕入伝票MF.企業伝票番号 
				LEFT JOIN S_電子帳簿データMF_納品明細書_企業 
					ON S_仕入伝票HF.企業CD = S_電子帳簿データMF_納品明細書_企業.企業CD 
					AND S_仕入伝票HF.企業伝票番号 = S_電子帳簿データMF_納品明細書_企業.企業伝票番号 
					AND S_仕入伝票MF.行番号 = S_電子帳簿データMF_納品明細書_企業.行番号
				LEFT JOIN S_伝票明細備考 
					ON S_仕入伝票HF.企業CD = S_伝票明細備考.企業CD 
					AND S_仕入伝票HF.企業伝票番号 = S_伝票明細備考.企業伝票番号 
					AND S_仕入伝票MF.行番号 = S_伝票明細備考.行番号 
			WHERE
				S_仕入伝票HF.企業CD = @kigyoCode 
				AND S_仕入伝票HF.企業伝票番号 = @vcrDenpyoNumber 
				AND ( 
				    --ヘッダー情報
					S_仕入伝票HF.精算仕入日                                != S_電子帳簿データHF_納品明細書_企業.精算仕入日 
					OR S_仕入伝票HF.伝票区分                               != S_電子帳簿データHF_納品明細書_企業.伝票区分 
					OR S_仕入伝票HF.仕入日                                 != S_電子帳簿データHF_納品明細書_企業.仕入日 
					OR S_仕入伝票HF.返品元年月                             != S_電子帳簿データHF_納品明細書_企業.返品元年月 
					OR S_仕入伝票HF.旧税率ﾌﾗｸﾞ                             != S_電子帳簿データHF_納品明細書_企業.旧税率ﾌﾗｸﾞ 
					OR S_仕入伝票ｻﾌﾞHF.消費税率                            != S_電子帳簿データHF_納品明細書_企業.消費税率 
					OR S_仕入伝票ｻﾌﾞHF.消費税率_軽減                       != S_電子帳簿データHF_納品明細書_企業.消費税率_軽減 
					OR S_仕入伝票HF.店舗伝票合計金額                       != S_電子帳簿データHF_納品明細書_企業.店舗伝票合計金額
					OR S_仕入伝票HF.店舗伝票外税対象金額                   != S_電子帳簿データHF_納品明細書_企業.店舗伝票外税対象金額
					OR S_仕入伝票HF.店舗伝票外税対象金額_標準税率対象      != S_電子帳簿データHF_納品明細書_企業.店舗伝票外税対象金額_標準税率対象
					OR S_仕入伝票HF.店舗伝票外税対象金額_軽減税率対象      != S_電子帳簿データHF_納品明細書_企業.店舗伝票外税対象金額_軽減税率対象
					OR S_仕入伝票HF.店舗伝票外税消費税金額                 != S_電子帳簿データHF_納品明細書_企業.店舗伝票外税消費税金額
					OR S_仕入伝票HF.店舗伝票外税消費税金額_標準税率対象    != S_電子帳簿データHF_納品明細書_企業.店舗伝票外税消費税金額_標準税率対象
					OR S_仕入伝票HF.店舗伝票外税消費税金額_軽減税率対象    != S_電子帳簿データHF_納品明細書_企業.店舗伝票外税消費税金額_軽減税率対象
					OR S_仕入伝票ｻﾌﾞHF.店舗伝票内税対象金額                != S_電子帳簿データHF_納品明細書_企業.店舗伝票内税対象金額
					OR S_仕入伝票ｻﾌﾞHF.店舗伝票内税対象金額_標準税率対象   != S_電子帳簿データHF_納品明細書_企業.店舗伝票内税対象金額_標準税率対象
					OR S_仕入伝票ｻﾌﾞHF.店舗伝票内税対象金額_軽減税率対象   != S_電子帳簿データHF_納品明細書_企業.店舗伝票内税対象金額_軽減税率対象
					OR S_仕入伝票ｻﾌﾞHF.店舗伝票内税消費税金額              != S_電子帳簿データHF_納品明細書_企業.店舗伝票内税消費税金額
					OR S_仕入伝票ｻﾌﾞHF.店舗伝票内税消費税金額_標準税率対象 != S_電子帳簿データHF_納品明細書_企業.店舗伝票内税消費税金額_標準税率対象
					OR S_仕入伝票ｻﾌﾞHF.店舗伝票内税消費税金額_軽減税率対象 != S_電子帳簿データHF_納品明細書_企業.店舗伝票内税消費税金額_軽減税率対象
					OR S_仕入伝票ｻﾌﾞHF.店舗伝票非課税対象金額              != S_電子帳簿データHF_納品明細書_企業.店舗伝票非課税対象金額
					OR S_仕入伝票HF.伝票合計金額                           != S_電子帳簿データHF_納品明細書_企業.伝票合計金額
					OR S_仕入伝票HF.伝票外税対象金額                       != S_電子帳簿データHF_納品明細書_企業.伝票外税対象金額
					OR S_仕入伝票HF.伝票外税対象金額_標準税率対象          != S_電子帳簿データHF_納品明細書_企業.伝票外税対象金額_標準税率対象
					OR S_仕入伝票HF.伝票外税対象金額_軽減税率対象          != S_電子帳簿データHF_納品明細書_企業.伝票外税対象金額_軽減税率対象
					OR S_仕入伝票HF.伝票外税消費税金額                     != S_電子帳簿データHF_納品明細書_企業.伝票外税消費税金額
					OR S_仕入伝票HF.伝票外税消費税金額_標準税率対象        != S_電子帳簿データHF_納品明細書_企業.伝票外税消費税金額_標準税率対象
					OR S_仕入伝票HF.伝票外税消費税金額_軽減税率対象        != S_電子帳簿データHF_納品明細書_企業.伝票外税消費税金額_軽減税率対象
					OR S_仕入伝票ｻﾌﾞHF.伝票内税対象金額                    != S_電子帳簿データHF_納品明細書_企業.伝票内税対象金額
					OR S_仕入伝票ｻﾌﾞHF.伝票内税対象金額_標準税率対象       != S_電子帳簿データHF_納品明細書_企業.伝票内税対象金額_標準税率対象
					OR S_仕入伝票ｻﾌﾞHF.伝票内税対象金額_軽減税率対象       != S_電子帳簿データHF_納品明細書_企業.伝票内税対象金額_軽減税率対象
					OR S_仕入伝票ｻﾌﾞHF.伝票内税消費税金額                  != S_電子帳簿データHF_納品明細書_企業.伝票内税消費税金額
					OR S_仕入伝票ｻﾌﾞHF.伝票内税消費税金額_標準税率対象     != S_電子帳簿データHF_納品明細書_企業.伝票内税消費税金額_標準税率対象
					OR S_仕入伝票ｻﾌﾞHF.伝票内税消費税金額_軽減税率対象     != S_電子帳簿データHF_納品明細書_企業.伝票内税消費税金額_軽減税率対象
					OR S_仕入伝票ｻﾌﾞHF.伝票非課税対象金額                  != S_電子帳簿データHF_納品明細書_企業.伝票非課税対象金額
					--明細情報
					OR S_仕入伝票MF.[仕入数量]       != S_電子帳簿データMF_納品明細書_企業.[仕入数量]
					OR S_仕入伝票MF.[仕入単価]       != S_電子帳簿データMF_納品明細書_企業.[仕入単価]
					OR S_仕入伝票MF.[店舗仕入単価]   != S_電子帳簿データMF_納品明細書_企業.[店舗仕入単価]
					OR S_仕入伝票MF.[仕入金額]       != S_電子帳簿データMF_納品明細書_企業.[仕入金額]
					OR S_仕入伝票MF.[店舗仕入金額]   != S_電子帳簿データMF_納品明細書_企業.[店舗仕入金額]
					OR S_伝票明細備考.[明細備考]     != S_電子帳簿データMF_納品明細書_企業.[出荷明細備考]
					OR S_仕入伝票MF.[消費税区分]     != S_電子帳簿データMF_納品明細書_企業.[消費税区分]
					OR S_仕入伝票MF.[消費税率区分]   != S_電子帳簿データMF_納品明細書_企業.[消費税率区分]
					OR S_仕入伝票MF.[税抜単価]       != S_電子帳簿データMF_納品明細書_企業.[税抜単価]
					OR S_仕入伝票MF.[店舗税抜単価]   != S_電子帳簿データMF_納品明細書_企業.[店舗税抜単価]
					OR S_仕入伝票MF.[単価消費税]     != S_電子帳簿データMF_納品明細書_企業.[単価消費税]
					OR S_仕入伝票MF.[店舗単価消費税] != S_電子帳簿データMF_納品明細書_企業.[店舗単価消費税]

				)
		)
		BEGIN
			INSERT 
			INTO S_履歴_電子帳簿データHF_納品明細書_企業( 
			    [企業CD]
			    , [企業伝票番号]
			    , [伝票区分]
			    , [仕入日]
			    , [精算仕入日]
			    , [返品元年月]
			    , [旧税率ﾌﾗｸﾞ]
			    , [消費税率]
			    , [消費税率_軽減]
			    , [店舗伝票合計金額]
			    , [店舗伝票外税対象金額]
			    , [店舗伝票外税対象金額_標準税率対象]
			    , [店舗伝票外税対象金額_軽減税率対象]
			    , [店舗伝票外税消費税金額]
			    , [店舗伝票外税消費税金額_標準税率対象]
			    , [店舗伝票外税消費税金額_軽減税率対象]
			    , [店舗伝票内税対象金額]
			    , [店舗伝票内税対象金額_標準税率対象]
			    , [店舗伝票内税対象金額_軽減税率対象]
			    , [店舗伝票内税消費税金額]
			    , [店舗伝票内税消費税金額_標準税率対象]
			    , [店舗伝票内税消費税金額_軽減税率対象]
			    , [店舗伝票非課税対象金額]
			    , [伝票合計金額]
			    , [伝票外税対象金額]
			    , [伝票外税対象金額_標準税率対象]
			    , [伝票外税対象金額_軽減税率対象]
			    , [伝票外税消費税金額]
			    , [伝票外税消費税金額_標準税率対象]
			    , [伝票外税消費税金額_軽減税率対象]
			    , [伝票内税対象金額]
			    , [伝票内税対象金額_標準税率対象]
			    , [伝票内税対象金額_軽減税率対象]
			    , [伝票内税消費税金額]
			    , [伝票内税消費税金額_標準税率対象]
			    , [伝票内税消費税金額_軽減税率対象]
			    , [伝票非課税対象金額]
			    , [改訂番号]
			    , [ﾕｰｻﾞID]
			    , [更新日付]
			) 
			SELECT 
			    [企業CD]
			    , [企業伝票番号]
			    , [伝票区分]
			    , [仕入日]
			    , [精算仕入日]
			    , [返品元年月]
			    , [旧税率ﾌﾗｸﾞ]
			    , [消費税率]
			    , [消費税率_軽減]
			    , [店舗伝票合計金額]
			    , [店舗伝票外税対象金額]
			    , [店舗伝票外税対象金額_標準税率対象]
			    , [店舗伝票外税対象金額_軽減税率対象]
			    , [店舗伝票外税消費税金額]
			    , [店舗伝票外税消費税金額_標準税率対象]
			    , [店舗伝票外税消費税金額_軽減税率対象]
			    , [店舗伝票内税対象金額]
			    , [店舗伝票内税対象金額_標準税率対象]
			    , [店舗伝票内税対象金額_軽減税率対象]
			    , [店舗伝票内税消費税金額]
			    , [店舗伝票内税消費税金額_標準税率対象]
			    , [店舗伝票内税消費税金額_軽減税率対象]
			    , [店舗伝票非課税対象金額]
			    , [伝票合計金額]
			    , [伝票外税対象金額]
			    , [伝票外税対象金額_標準税率対象]
			    , [伝票外税対象金額_軽減税率対象]
			    , [伝票外税消費税金額]
			    , [伝票外税消費税金額_標準税率対象]
			    , [伝票外税消費税金額_軽減税率対象]
			    , [伝票内税対象金額]
			    , [伝票内税対象金額_標準税率対象]
			    , [伝票内税対象金額_軽減税率対象]
			    , [伝票内税消費税金額]
			    , [伝票内税消費税金額_標準税率対象]
			    , [伝票内税消費税金額_軽減税率対象]
			    , [伝票非課税対象金額]
			    , [改訂番号]
			    , [ﾕｰｻﾞID]
			    , [更新日付]
			    
			FROM
			    S_電子帳簿データHF_納品明細書_企業 
			WHERE
			    S_電子帳簿データHF_納品明細書_企業.企業CD = @kigyoCode 
			    AND S_電子帳簿データHF_納品明細書_企業.企業伝票番号 = @vcrDenpyoNumber 
			  
			IF @@error <> 0 GOTO Error_RollBack
			
			INSERT 
			INTO [dbo].[S_履歴_電子帳簿データMF_納品明細書_企業] ( 
			    [企業CD]
			    , [企業伝票番号]
			    , [行番号]
			    , [仕入数量]
			    , [仕入単価]
			    , [店舗仕入単価]
			    , [仕入金額]
			    , [店舗仕入金額]
			    , [出荷明細備考]
			    , [消費税区分]
			    , [消費税率区分]
			    , [税抜単価]
			    , [店舗税抜単価]
			    , [単価消費税]
			    , [店舗単価消費税]
			    , [改訂番号]
			) 
			SELECT
			    MF.[企業CD]
			    , MF.[企業伝票番号]
			    , MF.[行番号]
			    , MF.[仕入数量]
			    , MF.[仕入単価]
			    , MF.[店舗仕入単価]
			    , MF.[仕入金額]
			    , MF.[店舗仕入金額]
			    , MF.[出荷明細備考]
			    , MF.[消費税区分]
			    , MF.[消費税率区分]
			    , MF.[税抜単価]
			    , MF.[店舗税抜単価]
			    , MF.[単価消費税]
			    , MF.[店舗単価消費税]
			    , HF.[改訂番号] 
			FROM
			    S_電子帳簿データHF_納品明細書_企業 HF 
			    INNER JOIN S_電子帳簿データMF_納品明細書_企業 MF 
			        ON HF.企業CD = MF.企業CD 
			        AND HF.企業伝票番号 = MF.企業伝票番号 
			WHERE
			    HF.企業CD = @kigyoCode 
			    AND HF.企業伝票番号 = @vcrDenpyoNumber			    

			IF @@error <> 0 GOTO Error_RollBack
			    
			UPDATE [S_電子帳簿データHF_納品明細書_企業] 
			SET
			    [精算仕入日]                            = S_仕入伝票HF.[精算仕入日]
			    , [返品元年月]                          = S_仕入伝票HF.[返品元年月]
			    , [消費税率]                            = S_仕入伝票ｻﾌﾞHF.[消費税率]
			    , [消費税率_軽減]                       = S_仕入伝票ｻﾌﾞHF.[消費税率_軽減]
			    , [店舗伝票合計金額]                    = S_仕入伝票HF.[店舗伝票合計金額]
			    , [店舗伝票外税対象金額]                = S_仕入伝票HF.[店舗伝票外税対象金額]
			    , [店舗伝票外税対象金額_標準税率対象]   = S_仕入伝票HF.[店舗伝票外税対象金額_標準税率対象]
			    , [店舗伝票外税対象金額_軽減税率対象]   = S_仕入伝票HF.[店舗伝票外税対象金額_軽減税率対象]
			    , [店舗伝票外税消費税金額]              = S_仕入伝票HF.[店舗伝票外税消費税金額]
			    , [店舗伝票外税消費税金額_標準税率対象] = S_仕入伝票HF.[店舗伝票外税消費税金額_標準税率対象]
			    , [店舗伝票外税消費税金額_軽減税率対象] = S_仕入伝票HF.[店舗伝票外税消費税金額_軽減税率対象]
			    , [店舗伝票内税対象金額]                = S_仕入伝票ｻﾌﾞHF.[店舗伝票内税対象金額]
			    , [店舗伝票内税対象金額_標準税率対象]   = S_仕入伝票ｻﾌﾞHF.[店舗伝票内税対象金額_標準税率対象]
			    , [店舗伝票内税対象金額_軽減税率対象]   = S_仕入伝票ｻﾌﾞHF.[店舗伝票内税対象金額_軽減税率対象]
			    , [店舗伝票内税消費税金額]              = S_仕入伝票ｻﾌﾞHF.[店舗伝票内税消費税金額]
			    , [店舗伝票内税消費税金額_標準税率対象] = S_仕入伝票ｻﾌﾞHF.[店舗伝票内税消費税金額_標準税率対象]
			    , [店舗伝票内税消費税金額_軽減税率対象] = S_仕入伝票ｻﾌﾞHF.[店舗伝票内税消費税金額_軽減税率対象]
			    , [店舗伝票非課税対象金額]              = S_仕入伝票ｻﾌﾞHF.[店舗伝票非課税対象金額]
			    , [伝票合計金額]                        = S_仕入伝票HF.[伝票合計金額]
			    , [伝票外税対象金額]                    = S_仕入伝票HF.[伝票外税対象金額]
			    , [伝票外税対象金額_標準税率対象]       = S_仕入伝票HF.[伝票外税対象金額_標準税率対象]
			    , [伝票外税対象金額_軽減税率対象]       = S_仕入伝票HF.[伝票外税対象金額_軽減税率対象]
			    , [伝票外税消費税金額]                  = S_仕入伝票HF.[伝票外税消費税金額]
			    , [伝票外税消費税金額_標準税率対象]     = S_仕入伝票HF.[伝票外税消費税金額_標準税率対象]
			    , [伝票外税消費税金額_軽減税率対象]     = S_仕入伝票HF.[伝票外税消費税金額_軽減税率対象]
			    , [伝票内税対象金額]                    = S_仕入伝票ｻﾌﾞHF.[伝票内税対象金額]
			    , [伝票内税対象金額_標準税率対象]       = S_仕入伝票ｻﾌﾞHF.[伝票内税対象金額_標準税率対象]
			    , [伝票内税対象金額_軽減税率対象]       = S_仕入伝票ｻﾌﾞHF.[伝票内税対象金額_軽減税率対象]
			    , [伝票内税消費税金額]                  = S_仕入伝票ｻﾌﾞHF.[伝票内税消費税金額]
			    , [伝票内税消費税金額_標準税率対象]     = S_仕入伝票ｻﾌﾞHF.[伝票内税消費税金額_標準税率対象]
			    , [伝票内税消費税金額_軽減税率対象]     = S_仕入伝票ｻﾌﾞHF.[伝票内税消費税金額_軽減税率対象]
			    , [伝票非課税対象金額]                  = S_仕入伝票ｻﾌﾞHF.[伝票非課税対象金額]
			    , [改訂番号]                            = [改訂番号] + 1
			    , [ﾕｰｻﾞID]                              = S_仕入伝票HF.[ﾕｰｻﾞID]
			    , [更新日付]                            = S_仕入伝票HF.[更新日付] 
			FROM
			    S_電子帳簿データHF_納品明細書_企業 
			    INNER JOIN S_仕入伝票HF 
			        ON S_電子帳簿データHF_納品明細書_企業.企業CD = S_仕入伝票HF.企業CD 
			        AND S_電子帳簿データHF_納品明細書_企業.企業伝票番号 = S_仕入伝票HF.企業伝票番号 
			    INNER JOIN S_仕入伝票ｻﾌﾞHF 
			        ON S_電子帳簿データHF_納品明細書_企業.企業CD = S_仕入伝票ｻﾌﾞHF.企業CD 
			        AND S_電子帳簿データHF_納品明細書_企業.企業伝票番号 = S_仕入伝票ｻﾌﾞHF.企業伝票番号 
			WHERE
			    S_電子帳簿データHF_納品明細書_企業.企業CD = @kigyoCode 
			    AND S_電子帳簿データHF_納品明細書_企業.企業伝票番号 = @vcrDenpyoNumber
			    
			IF @@error <> 0 GOTO Error_RollBack

			UPDATE [S_電子帳簿データMF_納品明細書_企業] 
			SET
			    [仕入数量] = S_仕入伝票MF.仕入数量
			    , [仕入単価] = S_仕入伝票MF.仕入単価
			    , [店舗仕入単価] = S_仕入伝票MF.店舗仕入単価
			    , [仕入金額] = S_仕入伝票MF.仕入金額
			    , [店舗仕入金額] = S_仕入伝票MF.店舗仕入金額
			    , [出荷明細備考] = S_伝票明細備考.明細備考
			    , [消費税区分] = S_仕入伝票MF.消費税区分
			    , [消費税率区分] = S_仕入伝票MF.消費税率区分
			    , [税抜単価] = S_仕入伝票MF.税抜単価
			    , [店舗税抜単価] = S_仕入伝票MF.店舗税抜単価
			    , [単価消費税] = S_仕入伝票MF.単価消費税
			    , [店舗単価消費税] = S_仕入伝票MF.店舗単価消費税 
			FROM
			    S_電子帳簿データMF_納品明細書_企業 
			    INNER JOIN S_仕入伝票MF 
			        ON S_電子帳簿データMF_納品明細書_企業.企業CD = S_仕入伝票MF.企業CD 
			        AND S_電子帳簿データMF_納品明細書_企業.企業伝票番号 = S_仕入伝票MF.企業伝票番号 
			        AND S_電子帳簿データMF_納品明細書_企業.行番号 = S_仕入伝票MF.行番号 
			    LEFT JOIN S_伝票明細備考 
			        ON S_電子帳簿データMF_納品明細書_企業.企業CD = S_伝票明細備考.企業CD 
			        AND S_電子帳簿データMF_納品明細書_企業.企業伝票番号 = S_伝票明細備考.企業伝票番号 
			        AND S_電子帳簿データMF_納品明細書_企業.行番号 = S_伝票明細備考.行番号
			WHERE
			    S_電子帳簿データMF_納品明細書_企業.企業CD = @kigyoCode 
			    AND S_電子帳簿データMF_納品明細書_企業.企業伝票番号 = @vcrDenpyoNumber	   
		END
		
		/* レコードデータの読込み */
		FETCH NEXT FROM csrKoushinDenpyo 
		      INTO @vcrDenpyoNumber
	END
	
	/* カーソルを閉じる */
	Close csrKoushinDenpyo
		
	/* カーソルを削除 */
	DEALLOCATE csrKoushinDenpyo
	
RETURN 0

/* エラー時処理 */
Error_RollBack:
RETURN @intError
GO

SET QUOTED_IDENTIFIER OFF 
GO

SET ANSI_NULLS ON 	
GO

