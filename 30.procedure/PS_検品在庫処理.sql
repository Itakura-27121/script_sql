SET QUOTED_IDENTIFIER ON 
GO
SET ANSI_NULLS ON 
GO

DROP PROCEDURE PS_検品在庫処理
GO

CREATE PROCEDURE PS_検品在庫処理
				 @KigyoCd int				/* 企業CD */
				,@DenpyoNum varchar(max)	/* 伝票番号 */
				,@UserID varchar(8)			/* ﾕｰｻﾞID */

AS
/************************************************************************
 *  オブジェクト: [PS_検品在庫処理]
 *  機能概要    : G_在庫F更新
 *  引数        : @KigyoCd   : 企業CD
 *              : @DenpyoNum : 企業伝票番号
 *              : @UserID    : ﾕｰｻﾞID
 *  戻り値      : エラーコード（正常時０）
 *  備考        : 複数の伝票をIN句で一括で処理するため、文字列のSQLをEXEC
 *  更新履歴    : 2001/02/27 Ver 001 by 山村
 *              : 2002/04/15 Rev1.1.0 在庫対応 by 中本
 *              : 2002/07/04 Rev1.1.1 S_仕入伝票MF更新部修正 by 中本
 *              : Rev 4.2.18   締チェックをVK_買掛制御日を見るように変更 by 山村
 *              : Rev 4.5.19   在庫F登録の年月判断のバグ修正 by 山村
 *              : Rev 7.6.19   発注入力摘要文言追加対応 by 飯塚
 *              : Rev 11.6.9   伝票番号桁数1000→4000に変更 by 山村
 *              : Rev 13.5.27  経費科目在庫計上区分および単価計算区分2対応 G_在庫FINSERT時のバグ修正 by 酒匂
 *              : Rev 13.9.22  INS時当月の最終仕入がセットされないバグ修正 G_在庫FINSERT時のバグ修正 by yamamura
 *              : Rev 14.1.6   S_仕入伝票ｻﾌﾞHF作成処理追加 by uchida
 *              : Rev 15.10.28 No.15_062 棚卸評価単価の計上仕様改善 G_在庫Fの更新方法修正 by 吉村
 *              : Rev 16.6.2   No.16_007 ホンダ開発 [S_仕入伝票ｻﾌﾞMF]の登録を追加  by 末永
 *              : Rev.17.4.27  No.17_013 タイムアウト・内部エラー改善  by 西野
 *              : Rev 18.6.15  No.18_029  【ウオクニ様対応含む】使用日対応(s-856)対応 by 石川
 *              : Rev 19.7.1   No.18_015 軽減税率対応(s-57) by 松尾
 ************************************************************************/

SET NoCount ON

/*------------------*/
/*		定義		*/
/*------------------*/

/* 共通変数 */
DECLARE @varSysDate		varchar(19)		/* ｼｽﾃﾑ日付 */
DECLARE @intError		int				/* ｴﾗｰｺｰﾄﾞ */
DECLARE	@ExecuteNo		int				/* 実行ｺｰﾄﾞ */
DECLARE @R_value		int				/* 戻り値 */

DECLARE @vcrSyokuzaiCd	varchar(13)     /* 企業食材CD */
DECLARE @vcrKigyo		numeric(8,0)    /* 企業CD */
DECLARE @vcrTenpo		numeric(4,0)    /* 店舗CD */
DECLARE @vcrBumon		numeric(4,0)   	/* 部門CD */
DECLARE @vcrSu			money    		/* 数量 */
DECLARE @vcrTenpoKin	numeric(9,0)    /* 店舗金額 */
DECLARE @vcrTenpoTan	money    		/* 店舗金額 */
DECLARE @vcrHonbuKin	numeric(9,0)   	/* 本部金額 */
DECLARE @vcrHonbuTan	money   		/* 本部金額 */
DECLARE @vcrDate		varchar(10)    	/* 精算仕入日 */
DECLARE @vcrKbn			int		    	/* 伝票区分 */
DECLARE @vcrDateShime	varchar(7)     	/* 在庫締日 */
DECLARE @vcrKeihiKeijoKbn	int		   	/* 経費科目在庫計上区分(0:計上しない、1:計上する)	Rev13.5.27 */
DECLARE @vcrKeihiKbn		int	    	/* 経費区分			   (0:仕入、	  1:経費)  		Rev13.5.27 */
DECLARE @vcrTankaKbnS		int	    	/* 単価計算区分2	   (0:部門単位、  1:店舗単位) 	Rev13.5.27 */
DECLARE @vcrZaikoMonth	varchar(7)     	/* 在庫F年月 */
DECLARE @vcrDateTana	varchar(10)    	/* 棚卸日 */
DECLARE @chkKigyo       numeric(8,0)    /* Check用企業CD */
DECLARE @intKessan				int 			/* 決算日 */
DECLARE @intGetudoFlg			int 			/* 月度ﾌﾗｸﾞ */

DECLARE @intZaikoFlg	int						/* 在庫ﾌﾗｸﾞ */
DECLARE @intWork_Z		int						/* 在庫ワーク変数 */
DECLARE @vcrDateTana_Saishin	varchar(10)    	/* 最新棚卸日 */
DECLARE @vcrGetsudo_From		varchar(10)     /* 月度範囲(From) */
DECLARE @vcrGetsudo_To 			varchar(10)     /* 月度範囲(TO) */
DECLARE @TsukiKbn 				int             /* 月区分 (0:当月,1:翌月) */

DECLARE @vcrKigyo_Den			numeric(8,0)    /* 企業CD */
DECLARE @vcrDenpyoNo			numeric(8,0)	/* 伝票番号 */
DECLARE @Taisyo_DenpyoNum		varchar(max)   /* 対象伝票番号 */

DECLARE @strSQL				varchar(max)  	/*SQL*/

/* 在庫ﾌｧｲﾙ更新用変数 */
DECLARE @intUpdateTypeOfLastShiire	int				/* 最終仕入更新区分 (0:更新なし、1:今回データで更新、2:既存仕入伝票データで更新) */
DECLARE @vcrTouLastShiireDate		varchar(10)		/* 当月末最終仕入日 */
DECLARE @vcrYokuLastShiireDate		varchar(10)		/* 翌月末最終仕入日 */

/*------------------*/
/*	 	処理		*/
/*------------------*/
	
	SET @varSysDate=REPLACE(CONVERT(varchar,GETDATE(),120),'-','/')			/* SYSTEM日付取得 */
	
	/* M_企業存在ﾁｪｯｸ */
	SELECT 
		@intKessan = 決算日,
		@intGetudoFlg = 月度ﾌﾗｸﾞ
	FROM 
		M_企業 
	WHERE 
		企業CD = @KigyoCd
	
	/* 選択された伝票から処理可能伝票のみを取得する */
	SET @strSQL = '
	DECLARE csrKoushinDenpyo CURSOR FOR 
	SELECT A_未検品分.企業CD,A_未検品分.企業伝票番号 
	FROM(
		SELECT  
			S_入出荷予定伝票MF.企業CD 
			,S_入出荷予定伝票MF.企業伝票番号 
			,COUNT(S_入出荷予定伝票MF.企業伝票番号) as 明細数 
			,M_在庫ｺﾝﾄﾛｰﾙ.企業CD as 在庫管理ﾌﾗｸﾞ 
		FROM S_入出荷予定伝票HF INNER JOIN S_入出荷予定伝票MF 
			ON S_入出荷予定伝票MF.企業CD = S_入出荷予定伝票HF.企業CD AND S_入出荷予定伝票MF.企業伝票番号 = S_入出荷予定伝票HF.企業伝票番号
		LEFT JOIN (SELECT 買掛締年月日 AS 年月日, 企業CD,仕入先CD FROM VK_買掛制御日 ) AS 買掛締F 
			ON S_入出荷予定伝票HF.企業CD=買掛締F.企業CD AND S_入出荷予定伝票HF.仕入先CD =買掛締F.仕入先CD 
		LEFT JOIN M_在庫ｺﾝﾄﾛｰﾙ ON 
			M_在庫ｺﾝﾄﾛｰﾙ.企業CD = S_入出荷予定伝票HF.企業CD
		WHERE 
			S_入出荷予定伝票MF.企業CD = ' + CONVERT(varchar,@KigyoCd) + 
		'	AND S_入出荷予定伝票MF.企業伝票番号 IN (' + @DenpyoNum + ') 
			AND (買掛締F.年月日 < S_入出荷予定伝票HF.精算仕入日 or 買掛締F.年月日 is null) 
			AND S_入出荷予定伝票HF.検品ﾌﾗｸﾞ=0 
		GROUP BY 
			S_入出荷予定伝票MF.企業CD,S_入出荷予定伝票MF.企業伝票番号,M_在庫ｺﾝﾄﾛｰﾙ.企業CD
	) as A_未検品分
	LEFT JOIN (
		SELECT 
			S_入出荷予定伝票MF.企業CD
			,S_入出荷予定伝票MF.企業伝票番号
			,COUNT(S_入出荷予定伝票MF.企業伝票番号) as 検品対象明細数 
		FROM S_入出荷予定伝票HF 
		INNER JOIN M_企業 ON M_企業.企業CD = S_入出荷予定伝票HF.企業CD
		INNER JOIN S_入出荷予定伝票MF 
			ON S_入出荷予定伝票MF.企業CD = S_入出荷予定伝票HF.企業CD AND S_入出荷予定伝票MF.企業伝票番号 = S_入出荷予定伝票HF.企業伝票番号
	
		LEFT JOIN (SELECT 買掛締年月日 AS 年月日, 企業CD,仕入先CD FROM VK_買掛制御日 ) AS 買掛締F 
			ON S_入出荷予定伝票HF.企業CD=買掛締F.企業CD AND S_入出荷予定伝票HF.仕入先CD =買掛締F.仕入先CD 
		LEFT JOIN (SELECT 
					締年月 AS 在庫締日,M_在庫ｺﾝﾄﾛｰﾙ.企業CD
					FROM M_在庫ｺﾝﾄﾛｰﾙ) AS 在庫締F 
			ON S_入出荷予定伝票HF.企業CD=在庫締F.企業CD
		LEFT JOIN (SELECT 年月 AS 在庫管理年月,企業CD,企業食材CD,店舗CD,部門CD FROM G_在庫F) AS 在庫F 
			ON S_入出荷予定伝票MF.企業CD=在庫F.企業CD 
			AND S_入出荷予定伝票MF.企業食材CD=在庫F.企業食材CD 
			AND S_入出荷予定伝票HF.店舗CD=在庫F.店舗CD 
			AND S_入出荷予定伝票HF.部門CD=在庫F.部門CD 
		WHERE 
			S_入出荷予定伝票MF.企業CD = ' + CONVERT(varchar,@KigyoCd) +
		'	AND S_入出荷予定伝票MF.企業伝票番号 IN (' + @DenpyoNum + ') 
			AND (買掛締F.年月日 < S_入出荷予定伝票HF.精算仕入日 or 買掛締F.年月日 is null) 
			AND S_入出荷予定伝票HF.検品ﾌﾗｸﾞ=0 
			AND dbo.fn_GetGetsudo(S_入出荷予定伝票HF.精算仕入日,決算日,月度ﾌﾗｸﾞ) BETWEEN
				CASE WHEN 在庫締日 IS NULL OR 在庫締日 = '''' THEN
					dbo.fn_GetGetsudo(REPLACE(CONVERT(varchar,DATEADD(m,-1,GETDATE()),120),''-'',''/''),決算日,月度ﾌﾗｸﾞ)
				ELSE
					LEFT(REPLACE(CONVERT(varchar,DATEADD(m,1,在庫締日+''/01''),120),''-'',''/''),7) END
				AND
				CASE WHEN 在庫締日 IS NULL OR 在庫締日 = '''' THEN
					dbo.fn_GetGetsudo(REPLACE(CONVERT(varchar,GETDATE(),120),''-'',''/''),決算日,月度ﾌﾗｸﾞ)
				ELSE
					LEFT(REPLACE(CONVERT(varchar,DATEADD(m,2,在庫締日+''/01''),120),''-'',''/''),7) END
			AND (((CASE WHEN 在庫締日 IS NULL OR 在庫締日 = '''' THEN
					dbo.fn_GetGetsudo(REPLACE(CONVERT(varchar,DATEADD(m,-1,GETDATE()),120),''-'',''/''),決算日,月度ﾌﾗｸﾞ)
				ELSE
					LEFT(REPLACE(CONVERT(varchar,DATEADD(m,1,在庫締日+''/01''),120),''-'',''/''),7) END
				= 在庫管理年月) OR
				(CASE WHEN 在庫締日 IS NULL OR 在庫締日 = '''' THEN
					dbo.fn_GetGetsudo(REPLACE(CONVERT(varchar,GETDATE(),120),''-'',''/''),決算日,月度ﾌﾗｸﾞ)
				ELSE
					LEFT(REPLACE(CONVERT(varchar,DATEADD(m,2,在庫締日+''/01''),120),''-'',''/''),7) END
				= 在庫管理年月)) OR 在庫管理年月 IS NULL)
		GROUP BY S_入出荷予定伝票MF.企業CD,S_入出荷予定伝票MF.企業伝票番号
	) as A_検品対象分
	ON A_未検品分.企業CD = A_検品対象分.企業CD
	AND A_未検品分.企業伝票番号 = A_検品対象分.企業伝票番号
	WHERE A_未検品分.明細数 = A_検品対象分.検品対象明細数
	OR A_未検品分.在庫管理ﾌﾗｸﾞ IS NULL'
	
	exec(@strSQL)
	IF @@error <> 0 GOTO Error_RollBack
	
	SET @Taisyo_DenpyoNum=''
	
	/* カーソルのオープン */
	OPEN csrKoushinDenpyo	
	
	/* レコードデータの読込み */
	FETCH NEXT FROM csrKoushinDenpyo 
	      INTO @vcrKigyo_Den,
			   @vcrDenpyoNo
	
	/* 対象食材がある場合のみ処理 */
	IF @@FETCH_STATUS <> -1 
	BEGIN
		SET @Taisyo_DenpyoNum = CONVERT(varchar,@vcrDenpyoNo)
		
		FETCH NEXT FROM csrKoushinDenpyo 
		      INTO @vcrKigyo_Den,
				   @vcrDenpyoNo
		
		/* 取得件数分繰り返す */
		WHILE @@FETCH_STATUS <> -1
		BEGIN
			SET @Taisyo_DenpyoNum = @Taisyo_DenpyoNum + ',' + CONVERT(varchar,@vcrDenpyoNo)
			
			FETCH NEXT FROM csrKoushinDenpyo 
			      INTO @vcrKigyo_Den,
					   @vcrDenpyoNo
		END
	END
	
	/* カーソルを閉じる */
	Close csrKoushinDenpyo
	
	/* カーソルを削除 */
	DEALLOCATE csrKoushinDenpyo	
	
	IF @Taisyo_DenpyoNum=''
		RETURN 0
	
	
	BEGIN TRANSACTION	/* トランザクション */
	
	
	/*---S_仕入伝票HF登録--------------------------------------------------------------------------------------------------*/
	SET @intError = 10				/* 実行番号のｾｯﾄ*/
	SET @strSQL = '
	INSERT INTO S_仕入伝票HF
	(
		 企業CD
		,企業伝票番号
		,元企業伝票番号
		,仕入先伝票番号
		,店舗CD
		,部門CD
		,仕入先CD
		,仕入先営業所CD
		,科目CD
		,発注日
		,仕入日
		,精算仕入日
		,検品区分
		,伝票区分
		,支払区分
		,店舗伝票合計金額
		,店舗伝票外税対象金額
		,店舗伝票外税消費税金額
		,伝票合計金額
		,伝票外税対象金額
		,伝票外税消費税金額
		,検品日時
		,摘要設定
		,ﾕｰｻﾞID
		,更新日付
		,返品元年月
		,旧税率ﾌﾗｸﾞ
		,店舗伝票外税対象金額_標準税率対象
		,店舗伝票外税対象金額_軽減税率対象
		,店舗伝票外税消費税金額_標準税率対象
		,店舗伝票外税消費税金額_軽減税率対象
		,伝票外税対象金額_標準税率対象
		,伝票外税対象金額_軽減税率対象
		,伝票外税消費税金額_標準税率対象
		,伝票外税消費税金額_軽減税率対象
	) 
	SELECT 
		 企業CD
		,企業伝票番号
		,元企業伝票番号
		,仕入先伝票番号
		,店舗CD
		,部門CD
		,仕入先CD
		,仕入先営業所CD
		,科目CD
		,発注日
		,仕入日
		,精算仕入日
		,検品区分
		,伝票区分
		,支払区分
		,店舗伝票合計金額
		,店舗伝票外税対象金額
		,店舗伝票外税消費税金額
		,伝票合計金額
		,伝票外税対象金額
		,伝票外税消費税金額
		,''' + @varSysDate + '''
		,摘要設定
		,''' + @UserID + '''
		,''' + @varSysDate + '''
		,返品元年月
		,旧税率ﾌﾗｸﾞ
		,店舗伝票外税対象金額_標準税率対象
		,店舗伝票外税対象金額_軽減税率対象
		,店舗伝票外税消費税金額_標準税率対象
		,店舗伝票外税消費税金額_軽減税率対象
		,伝票外税対象金額_標準税率対象
		,伝票外税対象金額_軽減税率対象
		,伝票外税消費税金額_標準税率対象
		,伝票外税消費税金額_軽減税率対象
	FROM 
		S_入出荷予定伝票HF 
	WHERE 
		企業CD = ' + CONVERT(varchar,@KigyoCd) + '
	AND 企業伝票番号 IN (' + @Taisyo_DenpyoNum + ') '
	
	exec(@strSQL)
	IF @@error <> 0 GOTO Error_RollBack
	
	
	/*---S_仕入伝票ｻﾌﾞHF登録--------------------------------------------------------------------------------------------------*/
	SET @intError = 50				/* 実行番号のｾｯﾄ*/
	SET @strSQL = '
	INSERT INTO S_仕入伝票ｻﾌﾞHF
	(
		企業CD
	   ,企業伝票番号
	   ,配送ﾊﾟﾀｰﾝCD
	   ,消費税率
	   ,伝票内税消費税金額
	   ,店舗伝票内税消費税金額
	   ,ﾕｰｻﾞID
	   ,更新日付
	   ,消費税率_軽減
	   ,店舗伝票内税対象金額
	   ,店舗伝票内税対象金額_標準税率対象
	   ,店舗伝票内税対象金額_軽減税率対象
	   ,店舗伝票内税消費税金額_標準税率対象
	   ,店舗伝票内税消費税金額_軽減税率対象
	   ,伝票内税対象金額
	   ,伝票内税対象金額_標準税率対象
	   ,伝票内税対象金額_軽減税率対象
	   ,伝票内税消費税金額_標準税率対象
	   ,伝票内税消費税金額_軽減税率対象
	   ,伝票非課税対象金額
	   ,店舗伝票非課税対象金額
	)
	SELECT 
		 企業CD
		,企業伝票番号
		,配送ﾊﾟﾀｰﾝCD
		,消費税率
		,伝票内税消費税金額
		,店舗伝票内税消費税金額
		,''' + @UserID + '''
		,''' + @varSysDate + '''
		,消費税率_軽減
		,店舗伝票内税対象金額
		,店舗伝票内税対象金額_標準税率対象
		,店舗伝票内税対象金額_軽減税率対象
		,店舗伝票内税消費税金額_標準税率対象
		,店舗伝票内税消費税金額_軽減税率対象
		,伝票内税対象金額
		,伝票内税対象金額_標準税率対象
		,伝票内税対象金額_軽減税率対象
		,伝票内税消費税金額_標準税率対象
		,伝票内税消費税金額_軽減税率対象
		,伝票非課税対象金額
		,店舗伝票非課税対象金額
	FROM
		S_入出荷予定伝票ｻﾌﾞHF
	WHERE
		企業CD = ' + CONVERT(varchar,@KigyoCd) + '
	AND 企業伝票番号 IN (' + @Taisyo_DenpyoNum + ')' 
	
	exec(@strSQL)
	IF @@error <> 0 GOTO Error_RollBack
	
	
	/*---S_仕入伝票MF登録--------------------------------------------------------------------------------------------------*/
	SET @intError = 20				/* 実行番号のｾｯﾄ*/
	SET @strSQL = '
	INSERT INTO S_仕入伝票MF
	(
		 企業CD
		,企業伝票番号
		,行番号
		,企業食材CD
		,業者食材CD
		,発注数量
		,出荷数量
		,仕入数量
		,店舗仕入単価
		,店舗仕入金額
		,仕入単価
		,仕入金額
		,摘要CD,摘要文言
		,ﾕｰｻﾞID
		,更新日付
		,消費税区分
		,消費税率区分
		,税抜単価
		,店舗税抜単価
		,単価消費税
		,店舗単価消費税
	)
	SELECT 
		 企業CD
		,企業伝票番号
		,行番号
		,企業食材CD
		,業者食材CD
		,発注数量
		,出荷数量
		,仕入数量
		,店舗仕入単価
		,店舗仕入金額
		,仕入単価
		,仕入金額
		,摘要CD
		,摘要文言
		,''' + @UserID + '''
		,''' + @varSysDate + '''
		,消費税区分
		,消費税率区分
		,税抜単価
		,店舗税抜単価
		,単価消費税
		,店舗単価消費税
	FROM 
		S_入出荷予定伝票MF
	WHERE 
		企業CD = ' + CONVERT(varchar,@KigyoCd) + '
	AND 企業伝票番号 IN (' + @Taisyo_DenpyoNum + ')'
	
	exec(@strSQL)
	IF @@error <> 0 GOTO Error_RollBack


	/*---S_仕入伝票ｻﾌﾞMF登録--------------------------------------------------------------------------------------------------*/
	SET @intError = 20				/* 実行番号のｾｯﾄ*/
	SET @strSQL = '
	INSERT INTO S_仕入伝票ｻﾌﾞMF
	(
		 企業CD
		,企業伝票番号
		,行番号
		,実施日
		,食種名
		,提供時間CD
		,料理名
		,発注書兼納品書番号
		,発注者
		,責任者
		,小分け行番号
		,ﾕｰｻﾞID
		,更新日付
	)
	SELECT 
		 企業CD
		,企業伝票番号
		,行番号
		,実施日
		,食種名
		,提供時間CD
		,料理名
		,発注書兼納品書番号
		,発注者
		,責任者
		,小分け行番号
		,''' + @UserID + '''
		,''' + @varSysDate + '''
	FROM 
		S_入出荷予定伝票ｻﾌﾞMF
	WHERE 
		企業CD = ' + CONVERT(varchar,@KigyoCd) + '
	AND 企業伝票番号 IN (' + @Taisyo_DenpyoNum + ')'
	
	exec(@strSQL)
	IF @@error <> 0 GOTO Error_RollBack
	
	
	/*---在庫ﾌｧｲﾙ更新--------------------------------------------------------------------------------------------------*/
	SET @strSQL = '
	DECLARE csrKoushinSyokuzai CURSOR FOR 
	SELECT
		 S_入出荷予定伝票HF.企業CD
		,S_入出荷予定伝票HF.店舗CD
		,S_入出荷予定伝票HF.部門CD
		,S_入出荷予定伝票MF.企業食材CD
		,SUM(仕入数量) AS 数量
		,SUM(店舗仕入金額) AS 店舗仕入金額
		,SUM(仕入金額) AS 本部仕入金額
		,MAX(店舗仕入単価) AS 店舗仕入単価
		,MAX(仕入単価) AS 本部仕入単価
		,S_入出荷予定伝票HF.精算仕入日
		,S_入出荷予定伝票HF.伝票区分
		,M_在庫ｺﾝﾄﾛｰﾙ.締年月
		,M_在庫ｺﾝﾄﾛｰﾙ.経費科目在庫計上区分
		,M_科目.経費区分
		,M_在庫ｺﾝﾄﾛｰﾙ.単価計算区分2
	FROM
		S_入出荷予定伝票HF
	INNER JOIN
		S_入出荷予定伝票MF
	ON
		S_入出荷予定伝票MF.企業CD = S_入出荷予定伝票HF.企業CD 
	AND S_入出荷予定伝票MF.企業伝票番号 = S_入出荷予定伝票HF.企業伝票番号
	LEFT JOIN
		M_在庫ｺﾝﾄﾛｰﾙ
	ON
		S_入出荷予定伝票HF.企業CD=M_在庫ｺﾝﾄﾛｰﾙ.企業CD
	LEFT JOIN
		M_科目
	ON
		S_入出荷予定伝票HF.企業CD=M_科目.企業CD
	AND S_入出荷予定伝票HF.科目CD=M_科目.科目CD
	WHERE
		M_在庫ｺﾝﾄﾛｰﾙ.企業CD Is not null
	and S_入出荷予定伝票MF.企業CD = ' + CONVERT(varchar,@KigyoCd) + '
	AND S_入出荷予定伝票MF.企業伝票番号 IN (' + @Taisyo_DenpyoNum + ')
	GROUP BY
		 S_入出荷予定伝票HF.企業CD
		,S_入出荷予定伝票HF.店舗CD
		,S_入出荷予定伝票HF.部門CD
		,S_入出荷予定伝票MF.企業食材CD
		,CASE WHEN S_入出荷予定伝票MF.仕入数量 > 0 THEN 0 ELSE 1 END
		,S_入出荷予定伝票HF.精算仕入日
		,S_入出荷予定伝票HF.伝票区分
		,M_在庫ｺﾝﾄﾛｰﾙ.締年月
		,M_在庫ｺﾝﾄﾛｰﾙ.経費科目在庫計上区分
		,M_科目.経費区分
		,M_在庫ｺﾝﾄﾛｰﾙ.単価計算区分2
	ORDER BY
		 S_入出荷予定伝票HF.企業CD
		,S_入出荷予定伝票HF.店舗CD
		,S_入出荷予定伝票HF.部門CD
		,S_入出荷予定伝票HF.精算仕入日
		,S_入出荷予定伝票MF.企業食材CD
		,CASE WHEN S_入出荷予定伝票MF.仕入数量 > 0 THEN 0 ELSE 1 END'
	
	exec (@strSQL)
	IF @@error <> 0 GOTO Error_RollBack
	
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
			   @vcrDateShime,
			   @vcrKeihiKeijoKbn,
			   @vcrKeihiKbn,
			   @vcrTankaKbnS
	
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
			SET @vcrZaikoMonth = ''
			SELECT
				 @intWork_Z = COUNT(*)
				,@vcrZaikoMonth = MAX(年月)
				,@vcrTouLastShiireDate = ISNULL(MAX(当月末最終仕入日), '')
				,@vcrYokuLastShiireDate = ISNULL(MAX(翌月末最終仕入日), '')
			FROM
				G_在庫F
			WHERE
				企業CD = @vcrKigyo
			AND 店舗CD = @vcrTenpo
			AND 部門CD = @vcrBumon
			AND 企業食材CD = @vcrSyokuzaiCd
			
			IF @vcrDateShime IS NULL OR @vcrDateShime = ''
			BEGIN
				/* 在庫締年月が存在しない場合 */
				IF @intWork_Z = 0
					/* 在庫ファイルが存在しない場合はシステム日付-1ヶ月を使用する */
					SET @vcrZaikoMonth = CONVERT(varchar(7),dbo.fn_GetGetsudo(REPLACE(CONVERT(varchar(10),DateAdd(m,-1,GETDATE()),120),'-','/'),@intKessan,@intGetudoFlg))
			END
			ELSE
			BEGIN
				/* 在庫締年月が存在する場合 */
				IF @intWork_Z = 0
					/* 在庫ファイルが存在しない場合は在庫締年月+1ヶ月を使用する */
					SET @vcrZaikoMonth = REPLACE(CONVERT(varchar(7),DateAdd(m,1,CONVERT(datetime,@vcrDateShime + '/01')),120),'-','/')
			END
			
			/* 対象月判定 */
			IF dbo.fn_GetGetsudo(@vcrDate,@intKessan,@intGetudoFlg) = @vcrZaikoMonth
				SET @TsukiKbn = 0	/* 当月 */
			ELSE 
				SET @TsukiKbn = 1	/* 翌月 */
			
			/* 在庫F登録・更新 */
			SET @intError = 30				/* 実行番号のｾｯﾄ*/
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
						,@vcrZaikoMonth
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
						,@UserID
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
					dbo.fn_GetGetsudoHanni(@vcrZaikoMonth,@intKessan,@intGetudoFlg)
				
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
				
				/* 在庫F更新前判定・最終仕入更新区分 (0:更新なし、1:今回データで更新) */
				SET @intUpdateTypeOfLastShiire = dbo.fn_GetUpdateTypeOfLastShiire(@vcrKbn, @vcrSu, @vcrDate, '', @TsukiKbn, 0, @vcrTouLastShiireDate, @vcrYokuLastShiireDate)
				
				IF NOT(@intUpdateTypeOfLastShiire = 0 AND @vcrSu = 0)
				BEGIN
					/* 在庫F更新（今回登録金額を加算） */
					UPDATE G_在庫F SET
						当月仕入入庫数		 = 当月仕入入庫数 
											 + CASE WHEN @TsukiKbn = 0 THEN @vcrSu ELSE 0 END,
						当月仕入入庫金額	 = 当月仕入入庫金額 
											 + CASE WHEN @TsukiKbn = 0 THEN @vcrTenpoKin ELSE 0 END,
						当月本部仕入入庫金額 = 当月本部仕入入庫金額 
											 + CASE WHEN @TsukiKbn = 0 THEN @vcrHonbuKin ELSE 0 END,
						翌月仕入入庫数		 = 翌月仕入入庫数 
											 + CASE WHEN @TsukiKbn = 1 THEN @vcrSu ELSE 0 END,
						翌月仕入入庫金額	 = 翌月仕入入庫金額 
											 + CASE WHEN @TsukiKbn = 1 THEN @vcrTenpoKin ELSE 0 END,
						翌月本部仕入入庫金額 = 翌月本部仕入入庫金額 
											 + CASE WHEN @TsukiKbn = 1 THEN @vcrHonbuKin ELSE 0 END,
						現在庫数			 = 現在庫数
											 + CASE WHEN @vcrDate > @vcrDateTana_Saishin THEN @vcrSu ELSE 0 END, 
						現在庫金額			 = 現在庫金額
											 + CASE WHEN @vcrDate > @vcrDateTana_Saishin THEN @vcrTenpoKin ELSE 0 END,
						現移動平均単価		 = ROUND((CASE WHEN (現在庫数 + CASE WHEN @vcrDate > @vcrDateTana_Saishin THEN @vcrSu ELSE 0 END) = 0
													  THEN 0
													  ELSE (現在庫金額 + CASE WHEN @vcrDate > @vcrDateTana_Saishin THEN @vcrTenpoKin ELSE 0 END)
													     / (現在庫数 + CASE WHEN @vcrDate > @vcrDateTana_Saishin THEN @vcrSu ELSE 0 END)
													  END
													 ),2),
						当月棚卸出庫数		 = 当月棚卸出庫数 
											 + CASE WHEN @vcrDate <= @vcrDateTana AND @TsukiKbn = 0 THEN @vcrSu ELSE 0 END,
						当月棚卸出庫金額	 = 当月棚卸出庫金額 
											 + CASE WHEN @vcrDate <= @vcrDateTana AND @TsukiKbn = 0 THEN @vcrTenpoKin ELSE 0 END,
						翌月棚卸出庫数		 = 翌月棚卸出庫数 
											 + CASE WHEN @vcrDate <= @vcrDateTana_Saishin AND ((@TsukiKbn = 1) OR (@TsukiKbn = 0 AND '0000/00/00' = @vcrDateTana))
											   THEN @vcrSu
											   ELSE 0
											   END,
						翌月棚卸出庫金額	 = 翌月棚卸出庫金額 
											 + CASE WHEN @vcrDate <= @vcrDateTana_Saishin AND ((@TsukiKbn = 1) OR (@TsukiKbn = 0 AND '0000/00/00' = @vcrDateTana))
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
						 = CASE WHEN @TsukiKbn = 0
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
			END
			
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
					   @vcrTenpoTan,
					   @vcrHonbuTan,
					   @vcrDate,
					   @vcrKbn,
					   @vcrDateShime,
					   @vcrKeihiKeijoKbn,
					   @vcrKeihiKbn,
					   @vcrTankaKbnS
		END
	END
	
	/* カーソルを閉じる */
	Close csrKoushinSyokuzai
	
	/* カーソルを削除 */
	DEALLOCATE csrKoushinSyokuzai
	
	
	/*---S_入出荷予定伝票HF　検品ﾌﾗｸﾞ更新--------------------------------------------------------------------------------------------------*/
	SET @intError = 40				/* 実行番号のｾｯﾄ*/
	SET @strSQL = '
	UPDATE S_入出荷予定伝票HF SET 
		 S_入出荷予定伝票HF.検品ﾌﾗｸﾞ=1
		,S_入出荷予定伝票HF.検品日時=''' + @varSysDate + '''
		,S_入出荷予定伝票HF.ﾕｰｻﾞID=''' + @UserID + '''
	FROM 
		S_入出荷予定伝票HF 
	WHERE 
		S_入出荷予定伝票HF.企業CD = ' +CONVERT(varchar,@KigyoCd) + '
	AND S_入出荷予定伝票HF.企業伝票番号 IN (' + @Taisyo_DenpyoNum + ')'
	
	exec(@strSQL)
	IF @@error <> 0 GOTO Error_RollBack
	
	COMMIT TRANSACTION		/* コミット */
	
	RETURN 0
	
/* エラー時処理 */
Error_RollBack:
	ROLLBACK TRANSACTION	/* ロールバック */
	RETURN @intError

GO
SET QUOTED_IDENTIFIER OFF 
GO
SET ANSI_NULLS ON 
GO

