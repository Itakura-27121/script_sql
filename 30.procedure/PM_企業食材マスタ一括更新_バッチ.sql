if exists (select * from dbo.sysobjects where id = object_id(N'[dbo].[PM_企業食材ﾏｽﾀ一括更新_バッチ]') and OBJECTPROPERTY(id, N'IsProcedure') = 1)
drop procedure [dbo].[PM_企業食材ﾏｽﾀ一括更新_バッチ]
GO

SET QUOTED_IDENTIFIER ON 
GO
SET ANSI_NULLS ON 
GO

/*⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔
//  関数名      : PM_企業食材ﾏｽﾀ一括更新_バッチ
//  版数        : 001
//  機能概要    : 食材承認、切換を一括で行う。
//  引数        : 
//  戻り値      : 
//  備考        : 
//  更新履歴    : 2014/05/23 新規作成 by 原田
//⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔*/

CREATE    PROCEDURE PM_企業食材ﾏｽﾀ一括更新_バッチ
    @KigyoCd			int             -- 企業CD
    ,@UserID			varchar(8)      -- ユーザーＩＤ
    ,@numGyosyaCd		int             -- 業者ＣＤ
    ,@chrUpdateFrom		varchar(19)     -- 更新日付From
    ,@chrUpdateTo		varchar(19)     -- 更新日付To
    ,@numSerchKbn		numeric(1,0)    -- 更新区分(2:新規のみ 3:更新のみ,4:新規+更新)
    ,@numAutoChangeKbn	numeric(1,0)	-- 自動切換区分(0:切換なし 1:切換あり）
AS
SET NoCount ON

/*------------------------------------------------------------------------*/
/*                             ワーク定義                                 */
/*------------------------------------------------------------------------*/
DECLARE @intError   int					-- ｴﾗｰNO
DECLARE @agstrQuery nvarchar(4000)		-- SQL文
DECLARE @vcrWhere_Sinki   varchar(8000)	-- Where句（新規分）
DECLARE @vcrWhere_Kousin  varchar(8000)	-- Where句（更新分）
DECLARE @agstrSQL   varchar(8000)		-- SQL文
DECLARE @varSysDate varchar(19)			-- ｼｽﾃﾑ日付

DECLARE @vcrSyokuzaiCd			varchar(13)     -- 業者企業食材CD
DECLARE @vcrSyokuzaiNm			varchar(50)     -- 企業食材名称
DECLARE @vcrSyokuzaiNm_Kana		varchar(50)     -- 企業食材ｶﾅ名称
DECLARE @numSyokuzaiID			numeric(12,0)   -- 業者食材ID
DECLARE @numSyokuzaiID_New		numeric(12,0)   -- 新食材ID
DECLARE @numSyokuzaiID_Old		numeric(12,0)   -- 旧食材ID
DECLARE @numDaibunrui			numeric(4,0)    -- 大分類CD
DECLARE @numChubunrui			numeric(4,0)    -- 中分類CD
DECLARE @vrcToriatukai_From		varchar(10)     -- 業者取扱開始日
DECLARE @vrcToriatukai_From_New varchar(10)     -- 新仕入先開始日
DECLARE @vcrKigyoShokuzaiCd		varchar(13)     -- 企業食材CD
DECLARE @numIninFlg				numeric(1,0)    -- 業者委任ﾌﾗｸﾞ
DECLARE @numGyosyaCode			numeric(8,0)    -- 業者CD
DECLARE @numSinGyosyaCd			numeric(8,0)    -- 新食材IDに紐付く業者CD
DECLARE @numKyuGyosyaCd			numeric(8,0)    -- 旧食材IDに紐付く業者CD


/* トランザクション */
BEGIN TRANSACTION

/*------------------------------------------------------------------------*/
/*               M_企業食材が存在しない場合、登録処理を実行               */
/*------------------------------------------------------------------------*/

/*  M_業者企業食材より情報を取得 */
SET @agstrQuery = ''
SET @agstrQuery = @agstrQuery + 'DECLARE csrKigyoSyokuzaiM CURSOR FOR '
SET @agstrQuery = @agstrQuery + 'SELECT TOP 1000 WK_業者ﾃﾞｰﾀ取得.企業食材CD,WK_業者ﾃﾞｰﾀ取得.企業食材名称,'
SET @agstrQuery = @agstrQuery + 'WK_業者ﾃﾞｰﾀ取得.企業食材ｶﾅ名称,WK_業者ﾃﾞｰﾀ取得.食材ID,WK_業者ﾃﾞｰﾀ取得.大分類CD,WK_業者ﾃﾞｰﾀ取得.中分類CD,WK_業者ﾃﾞｰﾀ取得.業者取扱開始日,'
SET @agstrQuery = @agstrQuery + 'M_企業食材.企業食材CD,WK_業者ﾃﾞｰﾀ取得.業者委任ﾌﾗｸﾞ,'
SET @agstrQuery = @agstrQuery + 'WK_業者ﾃﾞｰﾀ取得.業者CD '
SET @agstrQuery = @agstrQuery + 'FROM (SELECT M_業者企業食材.企業食材CD,M_業者企業食材.企業食材名称,M_業者企業食材.企業食材ｶﾅ名称,'
SET @agstrQuery = @agstrQuery + 'M_業者企業食材.業者CD,M_業者企業食材.業者食材CD,M_業者企業食材.企業CD,M_業者企業食材.食材ID,'
SET @agstrQuery = @agstrQuery + 'M_業者企業食材.大分類CD,M_業者企業食材.中分類CD,M_業者企業食材.相場品区分,M_業者企業食材.業者相場品区分,M_業者企業食材.諸口区分,'
SET @agstrQuery = @agstrQuery + 'VM_企業仕入先.相場品使用区分,VM_企業仕入先.業者委任ﾌﾗｸﾞ,M_業者企業食材.業者取扱開始日 '
SET @agstrQuery = @agstrQuery + 'FROM M_業者企業食材 INNER JOIN VM_企業仕入先 ON '
SET @agstrQuery = @agstrQuery + '(M_業者企業食材.企業CD = VM_企業仕入先.企業CD) AND (M_業者企業食材.業者CD = VM_企業仕入先.仕入先CD) '
SET @agstrQuery = @agstrQuery + 'WHERE (M_業者企業食材.企業CD=' + CONVERT(varchar,@KigyoCd) + ') AND '
SET @agstrQuery = @agstrQuery + '(M_業者企業食材.業者食材名称 Is Not NULL and M_業者企業食材.業者食材名称 <> ' + '''' + '''' + ') AND '
SET @agstrQuery = @agstrQuery + '(M_業者企業食材.業者食材ｶﾅ名称 Is Not NULL and M_業者企業食材.業者食材ｶﾅ名称 <> ' + '''' + '''' + ') AND '
SET @agstrQuery = @agstrQuery + '(M_業者企業食材.企業食材名称 Is Not NULL and M_業者企業食材.企業食材名称 <> ' + '''' + '''' + ') AND '
SET @agstrQuery = @agstrQuery + '(M_業者企業食材.企業食材ｶﾅ名称 Is Not NULL and M_業者企業食材.企業食材ｶﾅ名称 <> ' + '''' + '''' + ') AND '
SET @agstrQuery = @agstrQuery + '(M_業者企業食材.業者食材CD Is Not NULL and M_業者企業食材.業者食材CD <> ' + '''' + '''' + ') AND '
SET @agstrQuery = @agstrQuery + '((M_業者企業食材.企業反映日付 Is NULL OR M_業者企業食材.企業反映日付 = ' + '''' + '''' + ') '
SET @agstrQuery = @agstrQuery + ' OR (M_業者企業食材.企業反映日付 < CASE WHEN M_業者企業食材.修正日付 IS NULL THEN M_業者企業食材.登録日付 ELSE M_業者企業食材.修正日付 END ))'
SET @agstrQuery = @agstrQuery + ' AND ((CASE WHEN M_業者企業食材.修正日付 IS NULL THEN M_業者企業食材.登録日付 ELSE M_業者企業食材.修正日付 END)'
SET @agstrQuery = @agstrQuery + 'BETWEEN ' + '''' + @chrUpdateFrom + '''' + ' AND ' + '''' + @chrUpdateTo + '''' + ')'
SET @agstrQuery = @agstrQuery + ' AND VM_企業仕入先.仕入先CD= ' + convert(varchar,@numGyosyaCd)
SET @agstrQuery = @agstrQuery + ') AS WK_業者ﾃﾞｰﾀ取得 '

SET @agstrQuery = @agstrQuery + '  LEFT JOIN M_企業食材 ON (WK_業者ﾃﾞｰﾀ取得.企業食材CD = M_企業食材.企業食材CD) AND (WK_業者ﾃﾞｰﾀ取得.企業CD = M_企業食材.企業CD) '

SET @agstrQuery = @agstrQuery + ' WHERE WK_業者ﾃﾞｰﾀ取得.大分類CD <> 0'
SET @agstrQuery = @agstrQuery + '   AND (WK_業者ﾃﾞｰﾀ取得.企業食材CD IS NOT NULL and WK_業者ﾃﾞｰﾀ取得.企業食材CD <> ' + '''' + '''' + ') '

If @numSerchKbn = 2
	/* 食材自動承認区分 = 2(新規)の場合 */
	SET @agstrQuery = @agstrQuery + ' AND M_企業食材.企業食材CD IS NULL '
ELSE IF @numSerchKbn = 3
	/* 食材自動承認区分 = 3(更新)の場合 */
	SET @agstrQuery = @agstrQuery + ' AND M_企業食材.企業食材CD IS NOT NULL '

SET @agstrQuery = @agstrQuery + ' ORDER BY'
SET @agstrQuery = @agstrQuery + '       WK_業者ﾃﾞｰﾀ取得.企業食材CD'
SET @agstrQuery = @agstrQuery + '     , WK_業者ﾃﾞｰﾀ取得.業者CD'
SET @agstrQuery = @agstrQuery + '     , WK_業者ﾃﾞｰﾀ取得.業者食材CD'
	
EXEC(@agstrQuery)

/* カーソルのオープン */
OPEN csrKigyoSyokuzaiM

/* レコードデータの読込み */
FETCH NEXT FROM csrKigyoSyokuzaiM 
    INTO @vcrSyokuzaiCd,		 --業者企業食材コード
         @vcrSyokuzaiNm,		 --食材名称
         @vcrSyokuzaiNm_Kana,	 --食材ｶﾅ名称
         @numSyokuzaiID,		 --業者食材ID
         @numDaibunrui,			 --大分類コード
         @numChubunrui,			 --中分類コード
         @vrcToriatukai_From,	 --業者取扱開始日
         @vcrKigyoShokuzaiCd,	 --企業食材コード
         @numIninFlg,			 --業者委任ﾌﾗｸﾞ
		 @numGyosyaCode			 --業者コード


/* 取得件数が0の場合登録処理はしない */
IF @@FETCH_STATUS <> -1
BEGIN
    SET @vcrWhere_Sinki = ''
    SET @vcrWhere_Kousin = ''

    
    /* 取得件数分繰り返す */
    WHILE @@FETCH_STATUS <> -1
    BEGIN
        /* システム日付 */
        SET @varSysDate = REPLACE(CONVERT(varchar,GETDATE(),120),'-','/')
        
			SET @numSyokuzaiID_Old = NULL
			SET @numSyokuzaiID_New = NULL
			SET @numKyuGyosyaCd = NULL
			SET @numSinGyosyaCd = NULL
			SET @vrcToriatukai_From_New = NULL

			/* M_企業食材マスタの存在チェック */
			SELECT
				@numSyokuzaiID_Old = 旧食材ID,
				@numSyokuzaiID_New = 新食材ID,
				@vrcToriatukai_From_New = 新仕入先開始日,
				@numKyuGyosyaCd = 旧食材ID情報.業者CD,
				@numSinGyosyaCd = 新食材ID情報.業者CD
			FROM
				M_企業食材
			LEFT JOIN
				M_業者企業食材 AS 新食材ID情報
			ON M_企業食材.新食材ID = 新食材ID情報.食材ID
			LEFT JOIN 
				M_業者企業食材 AS 旧食材ID情報
			ON M_企業食材.旧食材ID = 旧食材ID情報.食材ID
			WHERE
				M_企業食材.企業CD = @KigyoCd
			AND M_企業食材.企業食材CD = @vcrSyokuzaiCd

        
        /* 企業食材マスタなし */
		IF (@numSyokuzaiID_Old IS NULL) and (@numSyokuzaiID_New IS NULL)
        BEGIN

			/* M_企業食材登録処理 */
            IF @vcrWhere_Sinki = ''
                SET @vcrWhere_Sinki = '食材ID IN (' + CONVERT(varchar,@numSyokuzaiID)
            ELSE
                SET @vcrWhere_Sinki = @vcrWhere_Sinki + ',' + CONVERT(varchar,@numSyokuzaiID)
            SET @intError = 0
            
            SET @agstrQuery = 'INSERT INTO M_企業食材 (' +
                              '企業CD,企業食材CD,企業食材名称,企業食材ｶﾅ名称,' +
                              '新仕入先開始日,旧食材ID,調理倍率,大分類CD,中分類CD,振替単価適用区分,新振替単価適用区分,新振替単価開始日,ﾕｰｻﾞID,更新日付' +
                              ')VALUES(' +
                              CONVERT(varchar,@KigyoCd) + ',' +
                              '''' + @vcrSyokuzaiCd + '''' + ',' +
                              '''' + @vcrSyokuzaiNm + '''' + ',' +
                              '''' + @vcrSyokuzaiNm_Kana + '''' + ',' +
                              '''9999/99/99''' + ',' + CONVERT(varchar,@numSyokuzaiID) + ',1,' +
                              CONVERT(varchar,@numDaibunrui) + ',' + CONVERT(varchar,@numChubunrui) + ',' +
                              '2,2,''9999/99/99'',' +
                              '''' + CONVERT(varchar,@UserID) + '''' + ',' +
                              '''' + @varSysDate + '''' + ')'
            EXEC(@agstrQuery)

            SET @intError = @@error
            IF @intError <> 0 GOTO ERROR_ROLLBACK
            
        END

		/* 企業食材マスタあり */
        ELSE
		BEGIN

			/* M_業者企業食材の業者取扱開始日=’0000/00/00’の時は、承認処理なしなので次のデータへ */
			IF @vrcToriatukai_From <> CONVERT(varchar,'0000/00/00')
			BEGIN
				/* @食材自動切換区分:あり  */
				IF @numAutoChangeKbn = 1
				BEGIN

					/* 新食材IDに入力がない場合 */
					IF CONVERT(varchar,@numSyokuzaiID_New) = '' OR CONVERT(varchar,@numSyokuzaiID_New) IS NULL OR CONVERT(varchar,@numSyokuzaiID_New) = '0'
					BEGIN

						/* 業者CDが同じ場合に承認処理を行う */
						IF @numGyosyaCode = @numKyuGyosyaCd
						BEGIN
							IF @vcrWhere_Kousin = ''
								SET @vcrWhere_Kousin = '食材ID IN (' + CONVERT(varchar,@numSyokuzaiID)
							ELSE
								SET @vcrWhere_Kousin = @vcrWhere_Kousin + ',' + CONVERT(varchar,@numSyokuzaiID)

							/* 企業食材の旧食材ID = M_業者企業食材の食材IDの場合 */
							If @numSyokuzaiID_Old = @numSyokuzaiID
							BEGIN
								/* 業者委任ﾌﾗｸﾞ = 1 の場合は更新 */
								If @numIninFlg = 1
								BEGIN
									SET @intError = 0
									SET @varSysDate = REPLACE(CONVERT(varchar,GETDATE(),120),'-','/')
									SET @agstrSQL = ''
									SET @agstrSQL = @agstrSQL + 'UPDATE M_企業食材'
									SET @agstrSQL = @agstrSQL + '   SET M_企業食材.企業食材名称 = M_業者企業食材.企業食材名称'
									SET @agstrSQL = @agstrSQL + '     , M_企業食材.企業食材ｶﾅ名称 = M_業者企業食材.企業食材ｶﾅ名称'
									SET @agstrSQL = @agstrSQL + '     , M_企業食材.大分類CD = M_業者企業食材.大分類CD'
									SET @agstrSQL = @agstrSQL + '     , M_企業食材.中分類CD = M_業者企業食材.中分類CD'
									SET @agstrSQL = @agstrSQL + '     , M_企業食材.ﾕｰｻﾞID = ' + '''' + @UserID  + ''''
									SET @agstrSQL = @agstrSQL + '     , M_企業食材.更新日付 = ' + '''' + @varSysDate + ''''
									SET @agstrSQL = @agstrSQL + '  FROM M_企業食材'
									SET @agstrSQL = @agstrSQL + ' INNER JOIN M_業者企業食材'
									SET @agstrSQL = @agstrSQL + '    ON M_企業食材.企業CD = M_業者企業食材.企業CD '
									SET @agstrSQL = @agstrSQL + '   AND M_企業食材.企業食材CD = M_業者企業食材.企業食材CD '
									SET @agstrSQL = @agstrSQL + ' WHERE 食材ID IN (' + CONVERT(varchar,@numSyokuzaiID) + ')'
									EXEC(@agstrSQL)

									SET @intError = @@error
									IF @intError <> 0 GOTO ERROR_ROLLBACK
								END
							END
							Else
							/* 企業食材の旧食材ID <> M_業者企業食材の食材IDの場合 */
							BEGIN
								SET @intError = 0
								SET @varSysDate = REPLACE(CONVERT(varchar,GETDATE(),120),'-','/')
								SET @agstrSQL = ''
								SET @agstrSQL = @agstrSQL + 'UPDATE M_企業食材'
								SET @agstrSQL = @agstrSQL + '   SET M_企業食材.新仕入先開始日 = M_業者企業食材.業者取扱開始日'
								SET @agstrSQL = @agstrSQL + '     , M_企業食材.新食材ID = ' + CONVERT(varchar,@numSyokuzaiID)
								SET @agstrSQL = @agstrSQL + '     , M_企業食材.ﾕｰｻﾞID = ' + '''' + @UserID  + ''''
								SET @agstrSQL = @agstrSQL + '     , M_企業食材.更新日付 = ' + '''' + @varSysDate + ''''

								/* 業者委任ﾌﾗｸﾞ = 1 の場合は以下も更新 */
								If @numIninFlg = 1
								BEGIN
									SET @agstrSQL = @agstrSQL + '     , M_企業食材.企業食材名称 = M_業者企業食材.企業食材名称'
									SET @agstrSQL = @agstrSQL + '     , M_企業食材.企業食材ｶﾅ名称 = M_業者企業食材.企業食材ｶﾅ名称'
									SET @agstrSQL = @agstrSQL + '     , M_企業食材.大分類CD = M_業者企業食材.大分類CD'
									SET @agstrSQL = @agstrSQL + '     , M_企業食材.中分類CD = M_業者企業食材.中分類CD'
								END

								SET @agstrSQL = @agstrSQL + '  FROM M_企業食材'
								SET @agstrSQL = @agstrSQL + ' INNER JOIN M_業者企業食材'
								SET @agstrSQL = @agstrSQL + '    ON M_企業食材.企業CD = M_業者企業食材.企業CD '
								SET @agstrSQL = @agstrSQL + '   AND M_企業食材.企業食材CD = M_業者企業食材.企業食材CD '
								SET @agstrSQL = @agstrSQL + ' WHERE 食材ID IN (' + CONVERT(varchar,@numSyokuzaiID) + ')'
								EXEC(@agstrSQL)

								SET @intError = @@error
								IF @intError <> 0 GOTO ERROR_ROLLBACK
							END
						END
					END

					ELSE
					BEGIN

						/* M_企業食材の新食材ID = M_業者企業食材の食材ID OR M_企業食材の旧食材ID = M_業者企業食材の食材IDの場合 */
						IF @numSyokuzaiID_New = @numSyokuzaiID OR @numSyokuzaiID_Old = @numSyokuzaiID
						BEGIN
							IF @vcrWhere_Kousin = ''
								SET @vcrWhere_Kousin = '食材ID IN (' + CONVERT(varchar,@numSyokuzaiID)
							ELSE
								SET @vcrWhere_Kousin = @vcrWhere_Kousin + ',' + CONVERT(varchar,@numSyokuzaiID)
							--業者委任ﾌﾗｸﾞ = 1 の場合は更新
							If @numIninFlg = 1
							BEGIN
								SET @intError = 0														
								SET @varSysDate = REPLACE(CONVERT(varchar,GETDATE(),120),'-','/')									
								SET @agstrSQL = ''												
								SET @agstrSQL = @agstrSQL + 'UPDATE M_企業食材'														
								SET @agstrSQL = @agstrSQL + '   SET M_企業食材.企業食材名称 = M_業者企業食材.企業食材名称'
								SET @agstrSQL = @agstrSQL + '     , M_企業食材.企業食材ｶﾅ名称 = M_業者企業食材.企業食材ｶﾅ名称'
								SET @agstrSQL = @agstrSQL + '     , M_企業食材.大分類CD = M_業者企業食材.大分類CD'
								SET @agstrSQL = @agstrSQL + '     , M_企業食材.中分類CD = M_業者企業食材.中分類CD'
								SET @agstrSQL = @agstrSQL + '     , M_企業食材.ﾕｰｻﾞID = ' + '''' + @UserID  + ''''
								SET @agstrSQL = @agstrSQL + '     , M_企業食材.更新日付 = ' + '''' + @varSysDate + ''''
								SET @agstrSQL = @agstrSQL + '  FROM M_企業食材'
								SET @agstrSQL = @agstrSQL + ' INNER JOIN M_業者企業食材'
								SET @agstrSQL = @agstrSQL + '    ON M_企業食材.企業CD = M_業者企業食材.企業CD '
								SET @agstrSQL = @agstrSQL + '   AND M_企業食材.企業食材CD = M_業者企業食材.企業食材CD '
								SET @agstrSQL = @agstrSQL + ' WHERE 食材ID IN (' + CONVERT(varchar,@numSyokuzaiID) + ')'
								EXEC(@agstrSQL)
					
								SET @intError = @@error
								IF @intError <> 0 GOTO ERROR_ROLLBACK
							END
						END	
						ELSE
						BEGIN	
								
							/* 業者CDが同じ場合に承認処理を行う */
							IF @numGyosyaCode = @numKyuGyosyaCd AND @numGyosyaCode = @numSinGyosyaCd
							BEGIN																	

								/*( M_企業食材の新仕入先開始日 < M_業者企業食材の業者取扱開始日の場合 )*/
								IF @vrcToriatukai_From_New < @vrcToriatukai_From
								BEGIN

									IF @vcrWhere_Kousin = ''
										SET @vcrWhere_Kousin = '食材ID IN (' + CONVERT(varchar,@numSyokuzaiID)
									ELSE
										SET @vcrWhere_Kousin = @vcrWhere_Kousin + ',' + CONVERT(varchar,@numSyokuzaiID)
									
									SET @intError = 0
									SET @varSysDate = REPLACE(CONVERT(varchar,GETDATE(),120),'-','/')
																				
									SET @agstrSQL = ''
									SET @agstrSQL = @agstrSQL + 'UPDATE M_企業食材'
									SET @agstrSQL = @agstrSQL + '   SET M_企業食材.旧食材ID = M_企業食材.新食材ID'
									SET @agstrSQL = @agstrSQL + '	  , M_企業食材.新仕入先開始日 = M_業者企業食材.業者取扱開始日'
									SET @agstrSQL = @agstrSQL + '     , M_企業食材.新食材ID = ' + CONVERT(varchar,@numSyokuzaiID)
									SET @agstrSQL = @agstrSQL + '     , M_企業食材.ﾕｰｻﾞID = ' + '''' + @UserID  + ''''
									SET @agstrSQL = @agstrSQL + '     , M_企業食材.更新日付 = ' + '''' + @varSysDate + ''''

									/* 業者委任ﾌﾗｸﾞ = 1 の場合は以下も更新 */
									If @numIninFlg = 1
									BEGIN
										SET @agstrSQL = @agstrSQL + '     , M_企業食材.企業食材名称 = M_業者企業食材.企業食材名称'
										SET @agstrSQL = @agstrSQL + '     , M_企業食材.企業食材ｶﾅ名称 = M_業者企業食材.企業食材ｶﾅ名称'
										SET @agstrSQL = @agstrSQL + '     , M_企業食材.大分類CD = M_業者企業食材.大分類CD'
										SET @agstrSQL = @agstrSQL + '     , M_企業食材.中分類CD = M_業者企業食材.中分類CD'
									END
						
									SET @agstrSQL = @agstrSQL + '  FROM M_企業食材'
									SET @agstrSQL = @agstrSQL + ' INNER JOIN M_業者企業食材'
									SET @agstrSQL = @agstrSQL + '    ON M_企業食材.企業CD = M_業者企業食材.企業CD '
									SET @agstrSQL = @agstrSQL + '   AND M_企業食材.企業食材CD = M_業者企業食材.企業食材CD '
									SET @agstrSQL = @agstrSQL + ' WHERE 食材ID IN (' + CONVERT(varchar,@numSyokuzaiID) + ')'															
									EXEC(@agstrSQL)

									SET @intError = @@error 														
									IF @intError <> 0 GOTO ERROR_ROLLBACK															
								END
							END
						END
					END
				END
--Add -S-
				/* @食材自動切換区分:なし  */
				ELSE
				BEGIN
					/* M_企業食材の新食材ID = M_業者企業食材の食材ID OR M_企業食材の旧食材ID = M_業者企業食材の食材IDの場合 */
					IF @numSyokuzaiID_New = @numSyokuzaiID OR @numSyokuzaiID_Old = @numSyokuzaiID
					BEGIN
						IF @vcrWhere_Kousin = ''
							SET @vcrWhere_Kousin = '食材ID IN (' + CONVERT(varchar,@numSyokuzaiID)
						ELSE
							SET @vcrWhere_Kousin = @vcrWhere_Kousin + ',' + CONVERT(varchar,@numSyokuzaiID)

						/* 業者委任ﾌﾗｸﾞ = 1 の場合は更新 */
						If @numIninFlg = 1
						BEGIN
							SET @intError = 0
							SET @varSysDate = REPLACE(CONVERT(varchar,GETDATE(),120),'-','/')
							SET @agstrSQL = ''
							SET @agstrSQL = @agstrSQL + 'UPDATE M_企業食材'
							SET @agstrSQL = @agstrSQL + '   SET M_企業食材.企業食材名称 = M_業者企業食材.企業食材名称'
							SET @agstrSQL = @agstrSQL + '     , M_企業食材.企業食材ｶﾅ名称 = M_業者企業食材.企業食材ｶﾅ名称'
							SET @agstrSQL = @agstrSQL + '     , M_企業食材.大分類CD = M_業者企業食材.大分類CD'
							SET @agstrSQL = @agstrSQL + '     , M_企業食材.中分類CD = M_業者企業食材.中分類CD'
							SET @agstrSQL = @agstrSQL + '     , M_企業食材.ﾕｰｻﾞID = ' + '''' + @UserID  + ''''
							SET @agstrSQL = @agstrSQL + '     , M_企業食材.更新日付 = ' + '''' + @varSysDate + ''''
							SET @agstrSQL = @agstrSQL + '  FROM M_企業食材'
							SET @agstrSQL = @agstrSQL + ' INNER JOIN M_業者企業食材'
							SET @agstrSQL = @agstrSQL + '    ON M_企業食材.企業CD = M_業者企業食材.企業CD '
							SET @agstrSQL = @agstrSQL + '   AND M_企業食材.企業食材CD = M_業者企業食材.企業食材CD '
							SET @agstrSQL = @agstrSQL + ' WHERE 食材ID IN (' + CONVERT(varchar,@numSyokuzaiID) + ')'
							EXEC(@agstrSQL)

							SET @intError = @@error
							IF @intError <> 0 GOTO ERROR_ROLLBACK
						END
					END
				END
--Add -E-
			END
		END

		/* レコードデータの読込み */
		FETCH NEXT FROM csrKigyoSyokuzaiM 
			INTO @vcrSyokuzaiCd,			--業者企業食材コード
				 @vcrSyokuzaiNm,			--食材名称
				 @vcrSyokuzaiNm_Kana,		--食材ｶﾅ名称
				 @numSyokuzaiID,			--業者食材ID
				 @numDaibunrui,				--大分類コード
				 @numChubunrui,				--中分類コード
				 @vrcToriatukai_From,		--業者取扱開始日
				 @vcrKigyoShokuzaiCd,		--企業食材コード
				 @numIninFlg,				--業者委任ﾌﾗｸﾞ
				 @numGyosyaCode				--業者コード

	END
END

/* カーソルを閉じる */
Close csrKigyoSyokuzaiM
	
/* カーソルを削除 */
DEALLOCATE csrKigyoSyokuzaiM

/*------------------------------------------------------------------------*/
/*                      承認対象の処理を実行（新規分）					  */
/*------------------------------------------------------------------------*/
/* 対象食材が存在する場合のみ */
IF @vcrWhere_Sinki<>''
BEGIN    
    SET @vcrWhere_Sinki = @vcrWhere_Sinki + ') '
    
    /* システム日付 */
    SET @varSysDate = REPLACE(CONVERT(varchar,GETDATE(),120),'-','/')
    SET @intError = 0
    
    SET @agstrSQL = ''
    SET @agstrSQL = @agstrSQL + 'UPDATE M_業者企業食材 '
    SET @agstrSQL = @agstrSQL + 'SET 新単価開始日 = 業者新単価開始日,'
    SET @agstrSQL = @agstrSQL + '本部旧売価 = 業者本部旧売価,'
    SET @agstrSQL = @agstrSQL + '本部新売価 = 業者本部新売価,'
    SET @agstrSQL = @agstrSQL + '店舗旧売価 = 業者店舗旧売価,'
    SET @agstrSQL = @agstrSQL + '店舗新売価 = 業者店舗新売価,'
    SET @agstrSQL = @agstrSQL + '単価単位 = 業者単価単位,'
    SET @agstrSQL = @agstrSQL + '発注入数 = 業者発注入数,'
    SET @agstrSQL = @agstrSQL + '発注単位 = 業者発注単位,'
    SET @agstrSQL = @agstrSQL + '消費税区分 = 業者消費税区分,'
    SET @agstrSQL = @agstrSQL + '発注区分 = 業者発注区分,'
    SET @agstrSQL = @agstrSQL + '物流区分 = 業者物流区分,'
    SET @agstrSQL = @agstrSQL + '新二次店開始日 = 業者新二次店開始日,'
    SET @agstrSQL = @agstrSQL + '二次店仕入先CD = 業者二次店仕入先CD,'
    SET @agstrSQL = @agstrSQL + '新二次店仕入先CD = 業者新二次店仕入先CD,'
    SET @agstrSQL = @agstrSQL + '相場品区分 = 業者相場品区分,'
    SET @agstrSQL = @agstrSQL + '企業反映ﾕｰｻﾞID = ' + '''' + @UserID  + ''','
    SET @agstrSQL = @agstrSQL + '企業反映日付 = ' + '''' + @varSysDate + ''''
    SET @agstrSQL = @agstrSQL + ',店舗旧単価適用区分 = 業者店舗旧単価適用区分'
    SET @agstrSQL = @agstrSQL + ',店舗新単価適用区分 = 業者店舗新単価適用区分'
    SET @agstrSQL = @agstrSQL + ',取扱開始日 = 業者取扱開始日'
    SET @agstrSQL = @agstrSQL + ',取扱終了日 = 業者取扱終了日'
    SET @agstrSQL = @agstrSQL + ' WHERE ' + @vcrWhere_Sinki
	
    EXEC(@agstrSQL)

    SET @intError = @@error 
    IF @intError <> 0 GOTO ERROR_ROLLBACK

END

/*------------------------------------------------------------------------*/
/*                      承認対象の処理を実行（更新分）					  */
/*------------------------------------------------------------------------*/
/* 対象食材が存在する場合のみ */
IF @vcrWhere_Kousin<>''
BEGIN    
    SET @vcrWhere_Kousin = @vcrWhere_Kousin + ') '

	/* システム日付 */
	SET @intError = 0
	SET @varSysDate = REPLACE(CONVERT(varchar,GETDATE(),120),'-','/')

	SET @agstrSQL = ''
	SET @agstrSQL = @agstrSQL + 'UPDATE M_業者企業食材'
	SET @agstrSQL = @agstrSQL + '   SET 新単価開始日 = 業者新単価開始日'
	SET @agstrSQL = @agstrSQL + '     , 本部旧売価 = 業者本部旧売価'
	SET @agstrSQL = @agstrSQL + '     , 本部新売価 = 業者本部新売価'
	SET @agstrSQL = @agstrSQL + '     , 店舗旧売価 = 業者店舗旧売価'
	SET @agstrSQL = @agstrSQL + '     , 店舗新売価 = 業者店舗新売価'
	SET @agstrSQL = @agstrSQL + '     , 単価単位 = 業者単価単位'
	SET @agstrSQL = @agstrSQL + '     , 発注入数 = 業者発注入数'
	SET @agstrSQL = @agstrSQL + '     , 発注単位 = 業者発注単位'
	SET @agstrSQL = @agstrSQL + '     , 消費税区分 = 業者消費税区分'
	SET @agstrSQL = @agstrSQL + '     , 発注区分 = 業者発注区分'
	SET @agstrSQL = @agstrSQL + '     , 物流区分 = 業者物流区分'
	SET @agstrSQL = @agstrSQL + '     , 新二次店開始日 = 業者新二次店開始日'
	SET @agstrSQL = @agstrSQL + '     , 二次店仕入先CD = 業者二次店仕入先CD'
	SET @agstrSQL = @agstrSQL + '     , 新二次店仕入先CD = 業者新二次店仕入先CD'
	SET @agstrSQL = @agstrSQL + '     , 相場品区分 = 業者相場品区分'
	SET @agstrSQL = @agstrSQL + '     , 企業反映ﾕｰｻﾞID = ' + '''' + @UserID  + ''''
	SET @agstrSQL = @agstrSQL + '     , 企業反映日付 = ' + '''' + @varSysDate + ''''
	SET @agstrSQL = @agstrSQL + '     , 店舗旧単価適用区分 = 業者店舗旧単価適用区分'
	SET @agstrSQL = @agstrSQL + '     , 店舗新単価適用区分 = 業者店舗新単価適用区分'
	SET @agstrSQL = @agstrSQL + '     , 取扱開始日 = 業者取扱開始日'
	SET @agstrSQL = @agstrSQL + '     , 取扱終了日 = 業者取扱終了日'
	SET @agstrSQL = @agstrSQL + '  FROM M_業者企業食材'
	SET @agstrSQL = @agstrSQL + '  LEFT JOIN M_企業仕入先'
	SET @agstrSQL = @agstrSQL + '    ON M_業者企業食材.企業CD = M_企業仕入先.企業CD'
	SET @agstrSQL = @agstrSQL + '   AND M_業者企業食材.業者CD = M_企業仕入先.仕入先CD'

	SET @agstrSQL = @agstrSQL + ' WHERE ' + @vcrWhere_Kousin


	EXEC(@agstrSQL)	

	SET @intError = @@error 
	IF @intError <> 0 GOTO ERROR_ROLLBACK
END

/*------------------------------------------------------------------------*/
/* 		正常終了時の処理												  */
/*------------------------------------------------------------------------*/
/* コミット */
COMMIT TRANSACTION
RETURN 0

/*------------------------------------------------------------------------*/
/* 		エラー時の処理													  */
/*------------------------------------------------------------------------*/
ERROR_ROLLBACK:
/* ロールバック */
ROLLBACK TRANSACTION
RETURN @intError


