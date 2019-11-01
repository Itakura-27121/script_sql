if exists (select * from dbo.sysobjects where id = object_id(N'[dbo].[PM_企業食材ﾏｽﾀ一括更新]') and OBJECTPROPERTY(id, N'IsProcedure') = 1)
drop procedure [dbo].[PM_企業食材ﾏｽﾀ一括更新]
GO

SET QUOTED_IDENTIFIER ON 
GO
SET ANSI_NULLS ON 
GO

/*⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔
//  関数名      : PM_企業食材ﾏｽﾀ一括更新
//  版数        : 001
//  機能概要    : 食材承認を一括で行う。
//  引数        : 
//  戻り値      : 
//  備考        : 
//  更新履歴    : 2001/06/01 Ver 001 by 中本
//              : 2001/06/14 Ver 002 by 山村　正常に一括更新されない修正
//              : 2001/10/04 Ver 003 by 山村　大分類､中分類を更新項目に追加
//              : 2001/12/13 Rev 1.1.0 by 山村　諸口、相場品の追加(一括承認不可)
//              : 2002/02/05 Rev 1.1.1 by 山村　新規が一括承認できないバグ修正
//              : 2002/03/14 Rev 1.2.1 by 山村　項目追加による修正
//              : 2002/03/20 Rev 1.3.1 by 山口　検索条件のみ一括更新対応
//              : 2002/03/27 Rev 1.4.1 by 山村　分類、食材名称の上書きを追加
//              : 2002/06/24 Rev 1.5.1 by 宮城   食材地区・店舗単価まで参照するように変更
//              : 2002/07/04 Rev 1.6.1 by 山村   大分類が入ってない場合は承認できないように変更
//              : 2002/07/31 Rev 1.7.1 by 山村   前回**は業者から企業への更新は行わないように変更
//              : 2005/10/05 Rev 5.8.18 by 安倍 単価適用区分追加対応
//              : 2007/03/16 Rev 7.3.16 by 山村 単価適用区分が承認されないバグ修正対応
//              : 2010/12/17 Rev 10.12.17 by 鈴木 バッチ起動モードを追加、更新のみ時に新規分の承認も行われるバグ修正
//              : 2011/01/06 Rev 11.1.6 by 神田 企業食材CD=""時の処理を追加
//              : Rev 12.12.9 by 鈴木 一度に大量の承認対象が発生した場合にエラーとなるバグを修正
//              : Rev 14.06.24 by 原田 M_業者企業食材の更新SQLを修正
//⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔*/

CREATE    PROCEDURE PM_企業食材ﾏｽﾀ一括更新
    @KigyoCd        int             -- 企業CD
    ,@UserID        varchar(8)      -- ユーザーＩＤ
    ,@numGyosyaCd   int             -- 業者ＣＤ
    ,@chrUpdateFrom varchar(19)     -- 更新日付From
    ,@chrUpdateTo   varchar(19)     -- 更新日付To
    ,@numSerchKbn   numeric(1,0)    -- 更新区分(1,4:新規+更新 2:新規のみ 3:更新のみ)
    ,@numBootKbn    numeric(1,0)    -- 起動区分(0:画面起動 1:バッチ起動)
AS
SET NoCount ON

/*------------------------------------------------------------------------*/
/*                             ワーク定義                                 */
/*------------------------------------------------------------------------*/
DECLARE @intError   int             -- ｴﾗｰNO
DECLARE @agstrQuery nvarchar(4000)  -- SQL文
DECLARE @intIdx     int             -- ループカウンタ
DECLARE @intIdx2    int             -- ループカウンタ
DECLARE @intStart   int             -- 開始文字位置
DECLARE @vcrWhere   varchar(8000)   -- Where句
DECLARE @agstrSQL   varchar(8000)   -- SQL文
DECLARE @intPoorRow int             -- 空行


DECLARE @vcrSyokuzaiCd      varchar(13)     -- 企業食材CD
DECLARE @vcrSyokuzaiNm      varchar(50)     -- 企業食材名称
DECLARE @vcrSyokuzaiNm_Kana varchar(50)     -- 企業食材ｶﾅ名称
DECLARE @numSyokuzaiID_Old  numeric(12,0)   -- 食材ID
DECLARE @numDaibunrui       numeric(4,0)    -- 大分類CD
DECLARE @numChubunrui       numeric(4,0)    -- 中分類CD
DECLARE @numSiyouKbn        numeric(1,0)    -- 相場品使用区分
DECLARE @varSysDate         varchar(19)     -- ｼｽﾃﾑ日付
DECLARE @vcrWK_KigyoSyokuzaiCd  varchar(13) -- 企業食材CD(重複チェック用)
DECLARE @numSyokuzaiID      numeric(12,0)   -- 食材ID
DECLARE @numShohizeiChosei  numeric(8,0)    -- 消費税調整
DECLARE @SyohizeiGK         numeric(10,0)   -- 消費税合計

/* トランザクション */
BEGIN TRANSACTION

/*------------------------------------------------------------------------*/
/*               M_企業食材が存在しない場合、登録処理を実行               */
/*------------------------------------------------------------------------*/

/* 新規分承認時のみ実行 */
IF @numSerchKbn = 1 OR @numSerchKbn = 2 OR @numSerchKbn = 4
BEGIN
    
    /*  M_業者企業食材より情報を取得 */
    SET @agstrQuery = ''
    SET @agstrQuery = @agstrQuery + 'DECLARE csrKigyoSyokuzaiM CURSOR FOR '
    SET @agstrQuery = @agstrQuery + 'SELECT TOP 1000 WK_業者ﾃﾞｰﾀ取得.企業食材CD,WK_業者ﾃﾞｰﾀ取得.企業食材名称,'
    SET @agstrQuery = @agstrQuery + 'WK_業者ﾃﾞｰﾀ取得.企業食材ｶﾅ名称,WK_業者ﾃﾞｰﾀ取得.食材ID,WK_業者ﾃﾞｰﾀ取得.大分類CD,WK_業者ﾃﾞｰﾀ取得.中分類CD,WK_業者ﾃﾞｰﾀ取得.相場品使用区分 '
    SET @agstrQuery = @agstrQuery + 'FROM (SELECT M_業者企業食材.企業食材CD,M_業者企業食材.企業食材名称,M_業者企業食材.企業食材ｶﾅ名称,'
    SET @agstrQuery = @agstrQuery + 'M_業者企業食材.業者CD,M_業者企業食材.業者食材CD,M_業者企業食材.企業CD,M_業者企業食材.食材ID,' 
    SET @agstrQuery = @agstrQuery + 'M_業者企業食材.大分類CD,M_業者企業食材.中分類CD,M_業者企業食材.相場品区分,M_業者企業食材.業者相場品区分,M_業者企業食材.諸口区分,VM_企業仕入先.相場品使用区分 ' 
    SET @agstrQuery = @agstrQuery + 'FROM M_業者企業食材 INNER JOIN VM_企業仕入先 ON '
    SET @agstrQuery = @agstrQuery + '(M_業者企業食材.企業CD = VM_企業仕入先.企業CD) AND (M_業者企業食材.業者CD = VM_企業仕入先.仕入先CD) '
    SET @agstrQuery = @agstrQuery + 'WHERE (M_業者企業食材.企業CD=' + CONVERT(varchar,@KigyoCd) + ') AND '
    SET @agstrQuery = @agstrQuery + '(M_業者企業食材.業者食材名称 Is Not NULL OR M_業者企業食材.業者食材名称 <> ' + '''' + '''' + ') AND '
    SET @agstrQuery = @agstrQuery + '(M_業者企業食材.業者食材ｶﾅ名称 Is Not NULL OR M_業者企業食材.業者食材ｶﾅ名称 <> ' + '''' + '''' + ') AND '
    SET @agstrQuery = @agstrQuery + '(M_業者企業食材.企業食材名称 Is Not NULL OR M_業者企業食材.企業食材名称 <> ' + '''' + '''' + ') AND ' 
    SET @agstrQuery = @agstrQuery + '(M_業者企業食材.企業食材ｶﾅ名称 Is Not NULL OR M_業者企業食材.企業食材ｶﾅ名称 <> ' + '''' + '''' + ') AND '
    SET @agstrQuery = @agstrQuery + '(M_業者企業食材.業者食材CD Is Not NULL OR M_業者企業食材.業者食材CD <> ' + '''' + '''' + ') AND '
    SET @agstrQuery = @agstrQuery + '(M_業者企業食材.企業反映日付 Is NULL OR M_業者企業食材.企業反映日付 = ' + '''' + '''' + ')'
    SET @agstrQuery = @agstrQuery + ' AND ((CASE WHEN M_業者企業食材.修正日付 IS NULL THEN M_業者企業食材.登録日付 ELSE M_業者企業食材.修正日付 END)'
    SET @agstrQuery = @agstrQuery + 'BETWEEN '  + '''' +  @chrUpdateFrom  + '''' +  ' AND '  + '''' +  @chrUpdateTo  + '''' +  ')' 
    IF @numGyosyaCd <> 0 
        SET @agstrQuery = @agstrQuery + ' AND VM_企業仕入先.仕入先CD= ' + convert(varchar,@numGyosyaCd)
    SET @agstrQuery = @agstrQuery + ') AS WK_業者ﾃﾞｰﾀ取得 '
    SET @agstrQuery = @agstrQuery + '  LEFT JOIN M_企業食材 ON (WK_業者ﾃﾞｰﾀ取得.企業食材CD = M_企業食材.企業食材CD) AND (WK_業者ﾃﾞｰﾀ取得.企業CD = M_企業食材.企業CD) '
    SET @agstrQuery = @agstrQuery + ' WHERE M_企業食材.企業食材CD IS NULL'
    SET @agstrQuery = @agstrQuery + '   AND WK_業者ﾃﾞｰﾀ取得.大分類CD <> 0'
    SET @agstrQuery = @agstrQuery + '   AND WK_業者ﾃﾞｰﾀ取得.企業食材CD IS NOT NULL '
    IF @numBootKbn = 0
        SET @agstrQuery = @agstrQuery + '   AND WK_業者ﾃﾞｰﾀ取得.業者相場品区分 <> 2'
    SET @agstrQuery = @agstrQuery + ' ORDER BY'
    SET @agstrQuery = @agstrQuery + '       WK_業者ﾃﾞｰﾀ取得.企業食材CD'
    SET @agstrQuery = @agstrQuery + '     , WK_業者ﾃﾞｰﾀ取得.業者CD'
    SET @agstrQuery = @agstrQuery + '     , WK_業者ﾃﾞｰﾀ取得.業者食材CD'
    
    EXEC(@agstrQuery)
    
    /* カーソルのオープン */
    OPEN csrKigyoSyokuzaiM
    
    /* レコードデータの読込み */
    FETCH NEXT FROM csrKigyoSyokuzaiM 
        INTO @vcrSyokuzaiCd,
             @vcrSyokuzaiNm,
             @vcrSyokuzaiNm_Kana,
             @numSyokuzaiID_Old,
             @numDaibunrui,
             @numChubunrui,
             @numSiyouKbn
    
    /* 取得件数が0の場合登録処理はしない */
    IF @@FETCH_STATUS <> -1 
    BEGIN
        
        SET @vcrWK_KigyoSyokuzaiCd = ''
        SET @vcrWhere = '' 
        
        /* 取得件数分繰り返す */
        WHILE @@FETCH_STATUS <> -1
        BEGIN
            
            /* システム日付 */
            SET @varSysDate = REPLACE(CONVERT(varchar,GETDATE(),120),'-','/')
            
            /* M_企業食材登録処理(重複データは省く) */
            IF @vcrWK_KigyoSyokuzaiCd <> @vcrSyokuzaiCd
            BEGIN
                
                IF @vcrWhere = ''
                    SET @vcrWhere = '食材ID IN (' + CONVERT(varchar,@numSyokuzaiID_Old) 
                ELSE
                    SET @vcrWhere = @vcrWhere + ',' + CONVERT(varchar,@numSyokuzaiID_Old)
                SET @intError = 0
                
                SET @agstrQuery = 'INSERT INTO M_企業食材 (' + 
                                  '企業CD,企業食材CD,企業食材名称,企業食材ｶﾅ名称,' + 
                                  '新仕入先開始日,旧食材ID,調理倍率,大分類CD,中分類CD,振替単価適用区分,新振替単価適用区分,新振替単価開始日,ﾕｰｻﾞID,更新日付' + 
                                  ')VALUES(' + 
                                  CONVERT(varchar,@KigyoCd) + ',' + 
                                  '''' + @vcrSyokuzaiCd + '''' + ',' + 
                                  '''' + @vcrSyokuzaiNm + '''' + ',' + 
                                  '''' + @vcrSyokuzaiNm_Kana + '''' + ',' + 
                                  '''9999/99/99''' + ',' + CONVERT(varchar,@numSyokuzaiID_Old) + ',1,' + 
                                  CONVERT(varchar,@numDaibunrui) + ',' + CONVERT(varchar,@numChubunrui) + ',' +
                                  '2,2,''9999/99/99'',' + 
                                  '''' + CONVERT(varchar,@UserID) + '''' + ',' + 
                                  '''' + @varSysDate + '''' + ')'
                
                EXEC(@agstrQuery)
                
                SET @intError = @@error 
                IF @intError <> 0 GOTO ERROR_ROLLBACK
                
            END
            
            /* 重複チェック用変数のセット */
            SET @vcrWK_KigyoSyokuzaiCd = @vcrSyokuzaiCd
            
            /* レコードデータの読込み */
            FETCH NEXT FROM csrKigyoSyokuzaiM 
                INTO @vcrSyokuzaiCd,
                     @vcrSyokuzaiNm,
                     @vcrSyokuzaiNm_Kana,
                     @numSyokuzaiID_Old,
                     @numDaibunrui,
                     @numChubunrui,
                     @numSiyouKbn
            
        END
    END
    
    /* カーソルを閉じる */
    Close csrKigyoSyokuzaiM
    	
    /* カーソルを削除 */
    DEALLOCATE csrKigyoSyokuzaiM
    
    /* M_業者企業食材の更新(対象食材が存在する場合のみ) */
    IF @vcrWhere<>''
    BEGIN
        
        SET @vcrWhere = @vcrWhere + ') '
        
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
        SET @agstrSQL = @agstrSQL + ' WHERE ' + @vcrWhere
        
        EXEC(@agstrSQL)
        
        SET @intError = @@error 
        IF @intError <> 0 GOTO ERROR_ROLLBACK
    
    END
END


/*------------------------------------------------------------------------*/
/*                          承認対象の処理を実行                          */
/*------------------------------------------------------------------------*/

/* 条件文作成 */
SET @vcrWhere = ''
SET @vcrWhere = @vcrWhere + ' (企業反映日付 < CASE WHEN 修正日付 IS NULL THEN 登録日付 ELSE 修正日付 END)'
IF @numBootKbn = 0
    SET @vcrWhere = @vcrWhere + ' AND M_業者企業食材.相場品区分 = M_業者企業食材.業者相場品区分'
SET @vcrWhere = @vcrWhere + ' AND M_業者企業食材.企業CD = ' + CONVERT(varchar,@KigyoCd)

-- 新規のみ
IF @numSerchKbn = 2
BEGIN
    SET @vcrWhere = @vcrWhere +  ' AND (M_業者企業食材.企業反映日付 Is NULL OR M_業者企業食材.企業反映日付 = ' + '''' + '''' + ')'
    SET @vcrWhere = @vcrWhere +  ' AND ((CASE WHEN M_業者企業食材.修正日付 IS NULL THEN M_業者企業食材.登録日付 ELSE M_業者企業食材.修正日付 END)'
    SET @vcrWhere = @vcrWhere +  'BETWEEN '  + '''' +  @chrUpdateFrom  + '''' +  ' AND '  + '''' +  @chrUpdateTo  + '''' +  ')' 
END

-- 更新のみ
IF @numSerchKbn = 3
BEGIN
    SET @vcrWhere = @vcrWhere +  ' AND (M_業者企業食材.企業反映日付 Is Not NULL AND M_業者企業食材.企業反映日付 <> ' + '''' + '''' + ')'
    SET @vcrWhere = @vcrWhere +  ' AND (M_業者企業食材.修正日付 Is Not Null AND M_業者企業食材.修正日付 <> ' + '''' + '''' + ')'
    SET @vcrWhere = @vcrWhere +  ' AND (M_業者企業食材.企業反映日付 < M_業者企業食材.修正日付)'
    SET @vcrWhere = @vcrWhere +  ' AND (M_業者企業食材.修正日付 BETWEEN ' + '''' + @chrUpdateFrom + '''' + ' AND '  + '''' + @chrUpdateTo + '''' + ')'
END

-- 新規・更新
IF @numSerchKbn = 1 or @numSerchKbn = 4
BEGIN
    SET @vcrWhere = @vcrWhere +  ' AND (((M_業者企業食材.企業反映日付 Is NULL OR M_業者企業食材.企業反映日付 = ' + '''' + '''' + ')'
    SET @vcrWhere = @vcrWhere +  ' AND ((CASE WHEN M_業者企業食材.修正日付 IS NULL THEN M_業者企業食材.登録日付 ELSE M_業者企業食材.修正日付 END)'
    SET @vcrWhere = @vcrWhere +  'BETWEEN '  + '''' +  @chrUpdateFrom  + '''' +  ' AND '  + '''' +  @chrUpdateTo  + '''' +  '))' 
    SET @vcrWhere = @vcrWhere +  ' OR ((M_業者企業食材.企業反映日付 Is Not NULL AND M_業者企業食材.企業反映日付 <> ' + '''' + '''' + ')'
    SET @vcrWhere = @vcrWhere +  ' AND (M_業者企業食材.修正日付 Is Not Null AND M_業者企業食材.修正日付 <> ' + '''' + '''' + ')'
    SET @vcrWhere = @vcrWhere +  ' AND (M_業者企業食材.企業反映日付 < M_業者企業食材.修正日付)'
    SET @vcrWhere = @vcrWhere +  ' AND (M_業者企業食材.修正日付 BETWEEN ' + '''' + @chrUpdateFrom + '''' + ' AND '  + '''' + @chrUpdateTo + '''' + ')))'
END

IF @numGyosyaCd <> 0 
    SET @vcrWhere = @vcrWhere + ' AND M_業者企業食材.業者CD= ' + convert(varchar,@numGyosyaCd)

/* M_企業食材を更新 */
SET @intError = 0
SET @varSysDate = REPLACE(CONVERT(varchar,GETDATE(),120),'-','/')

SET @agstrSQL = ''
SET @agstrSQL = @agstrSQL + 'UPDATE M_企業食材'
SET @agstrSQL = @agstrSQL + '   SET M_企業食材.企業食材名称 = M_業者企業食材.企業食材名称'
SET @agstrSQL = @agstrSQL + '     , M_企業食材.企業食材ｶﾅ名称 = M_業者企業食材.企業食材ｶﾅ名称'
SET @agstrSQL = @agstrSQL + '     , M_企業食材.大分類CD = M_業者企業食材.大分類CD'
SET @agstrSQL = @agstrSQL + '     , M_企業食材.中分類CD = M_業者企業食材.中分類CD'
SET @agstrSQL = @agstrSQL + '     , M_企業食材.ﾕｰｻﾞID= ' + '''' + @UserID  + ''''
SET @agstrSQL = @agstrSQL + '     , M_企業食材.更新日付=' + '''' + @varSysDate + ''''
SET @agstrSQL = @agstrSQL + '  FROM M_企業食材' 
SET @agstrSQL = @agstrSQL + ' INNER JOIN M_業者企業食材'
SET @agstrSQL = @agstrSQL + '    ON M_企業食材.企業CD = M_業者企業食材.企業CD '
SET @agstrSQL = @agstrSQL + '   AND M_企業食材.企業食材CD = M_業者企業食材.企業食材CD '
SET @agstrSQL = @agstrSQL + ' INNER JOIN VM_企業仕入先'
SET @agstrSQL = @agstrSQL + '    ON VM_企業仕入先.企業CD = M_業者企業食材.企業CD'
SET @agstrSQL = @agstrSQL + '   AND VM_企業仕入先.仕入先CD = M_業者企業食材.業者CD'
SET @agstrSQL = @agstrSQL + ' WHERE ' + @vcrWhere
SET @agstrSQL = @agstrSQL + '   AND (   M_業者企業食材.食材ID = M_企業食材.旧食材ID'
SET @agstrSQL = @agstrSQL + '        OR M_業者企業食材.食材ID = M_企業食材.新食材ID) '
SET @agstrSQL = @agstrSQL + '   AND VM_企業仕入先.業者委任ﾌﾗｸﾞ = 1 '
SET @agstrSQL = @agstrSQL + '   AND M_業者企業食材.大分類CD <> 0'

EXEC(@agstrSQL)

SET @intError = @@error 
IF @intError <> 0 GOTO ERROR_ROLLBACK


/* M_業者企業食材を更新 */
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
SET @agstrSQL = @agstrSQL + '  LEFT JOIN M_企業食材'
SET @agstrSQL = @agstrSQL + '    ON M_企業食材.企業CD = M_業者企業食材.企業CD'
SET @agstrSQL = @agstrSQL + '   AND M_企業食材.企業食材CD = M_業者企業食材.企業食材CD'
SET @agstrSQL = @agstrSQL + '  LEFT JOIN M_食材地区単価'
SET @agstrSQL = @agstrSQL + '    ON M_食材地区単価.企業CD = M_業者企業食材.企業CD'
SET @agstrSQL = @agstrSQL + '   AND M_食材地区単価.企業食材CD = M_業者企業食材.企業食材CD'
SET @agstrSQL = @agstrSQL + '  LEFT JOIN M_食材店舗単価'
SET @agstrSQL = @agstrSQL + '    ON M_食材店舗単価.企業CD = M_業者企業食材.企業CD'
SET @agstrSQL = @agstrSQL + '   AND M_食材店舗単価.企業食材CD = M_業者企業食材.企業食材CD'
SET @agstrSQL = @agstrSQL + ' WHERE ' + @vcrWhere
SET @agstrSQL = @agstrSQL + '   AND (M_業者企業食材.食材ID = M_企業食材.旧食材ID OR '
SET @agstrSQL = @agstrSQL + '        M_業者企業食材.食材ID = M_企業食材.新食材ID OR  '
SET @agstrSQL = @agstrSQL + '        M_業者企業食材.食材ID = M_食材地区単価.旧食材ID OR '
SET @agstrSQL = @agstrSQL + '        M_業者企業食材.食材ID = M_食材地区単価.新食材ID OR '
SET @agstrSQL = @agstrSQL + '        M_業者企業食材.食材ID = M_食材店舗単価.旧食材ID OR '
SET @agstrSQL = @agstrSQL + '        M_業者企業食材.食材ID = M_食材店舗単価.新食材ID)'
SET @agstrSQL = @agstrSQL + '   AND (   (M_企業仕入先.業者委任ﾌﾗｸﾞ = 1 AND M_業者企業食材.大分類CD <> 0)'
SET @agstrSQL = @agstrSQL + '        OR (M_業者企業食材.食材ID <> M_企業食材.旧食材ID AND M_業者企業食材.食材ID <> M_企業食材.新食材ID)'
SET @agstrSQL = @agstrSQL + '        OR M_企業仕入先.業者委任ﾌﾗｸﾞ = 0)'

EXEC(@agstrSQL)

SET @intError = @@error 
IF @intError <> 0 GOTO ERROR_ROLLBACK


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


GO
SET QUOTED_IDENTIFIER OFF 
GO
SET ANSI_NULLS ON 
GO

