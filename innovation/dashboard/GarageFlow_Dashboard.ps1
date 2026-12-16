# GarageFlow - Vehicle Repair Management System
# Student: Bizimana Credo | Student ID: 20252SEN031 | Group: I
# Windows PowerShell 5.1 / WinForms / Oracle SQL*Plus 21c.
# No schema changes, no stored credentials, no external dependencies.
$ErrorActionPreference = 'Stop'
Add-Type -AssemblyName System.Windows.Forms
Add-Type -AssemblyName System.Drawing
Add-Type -AssemblyName System.Data
Add-Type -AssemblyName Microsoft.VisualBasic
[System.Windows.Forms.Application]::EnableVisualStyles()

$script:pdb = 'I_20252SEN031_CREDO_GF_DB'
$script:sqlplus = Get-Command sqlplus.exe -ErrorAction SilentlyContinue
if (-not $script:sqlplus) {
    [void][System.Windows.Forms.MessageBox]::Show('SQL*Plus was not found. Run where sqlplus in CMD and ensure Oracle bin is on PATH.','GarageFlow')
    exit 1
}
$script:connected = $false
$script:busy = $false
$script:logText = ''
$script:navy = [System.Drawing.Color]::FromArgb(19,38,55)
$script:teal = [System.Drawing.Color]::FromArgb(16,106,108)
$script:light = [System.Drawing.Color]::FromArgb(242,246,248)
$script:white = [System.Drawing.Color]::White
$script:ink = [System.Drawing.Color]::FromArgb(23,41,53)
$script:muted = [System.Drawing.Color]::FromArgb(92,113,124)
$script:danger = [System.Drawing.Color]::FromArgb(153,48,49)

function New-Label([string]$text,[int]$size=10,[bool]$bold=$false,[System.Drawing.Color]$color=$script:ink) {
    $l=New-Object System.Windows.Forms.Label
    $l.Text=$text; $l.AutoSize=$true; $l.ForeColor=$color
    $style=[System.Drawing.FontStyle]::Regular
    if ($bold) {$style=[System.Drawing.FontStyle]::Bold}
    $l.Font=New-Object System.Drawing.Font('Segoe UI',$size,$style)
    return $l
}
function New-Text([int]$width=170,[int]$limit=60,[string]$value='') {
    $t=New-Object System.Windows.Forms.TextBox
    $t.Width=$width; $t.MaxLength=$limit; $t.Text=$value
    $t.Margin=New-Object System.Windows.Forms.Padding(3,3,12,3)
    return $t
}
function New-Button([string]$text,[int]$width=125,[string]$kind='primary') {
    $b=New-Object System.Windows.Forms.Button
    $b.Text=$text; $b.Width=$width; $b.Height=34; $b.FlatStyle='Flat'
    $b.FlatAppearance.BorderSize=0; $b.Cursor=[System.Windows.Forms.Cursors]::Hand
    $b.BackColor=$script:teal; $b.ForeColor=$script:white
    if($kind -eq 'secondary') {$b.BackColor=[System.Drawing.Color]::FromArgb(223,234,236);$b.ForeColor=$script:ink}
    if($kind -eq 'danger') {$b.BackColor=$script:danger}
    $b.Margin=New-Object System.Windows.Forms.Padding(3,3,7,3)
    return $b
}
function New-Flow([bool]$wrap=$true) {
    $p=New-Object System.Windows.Forms.FlowLayoutPanel
    $p.Dock='Fill';$p.WrapContents=$wrap;$p.FlowDirection='LeftToRight'
    $p.AutoScroll=$true
    return $p
}
function New-Field([string]$label,$control,[int]$width=190) {
    $p=New-Object System.Windows.Forms.Panel
    $p.Width=$width;$p.Height=57;$p.Margin=New-Object System.Windows.Forms.Padding(4,3,5,3)
    $l=New-Label $label 9 $false $script:muted
    $l.Location=New-Object System.Drawing.Point(3,0)
    $control.Location=New-Object System.Drawing.Point(3,20)
    $p.Controls.Add($l);$p.Controls.Add($control)
    return $p
}
function New-Layout([int]$rows,[int]$columns=1) {
    $t=New-Object System.Windows.Forms.TableLayoutPanel
    $t.Dock='Fill';$t.RowCount=$rows;$t.ColumnCount=$columns
    $t.Margin=New-Object System.Windows.Forms.Padding(0)
    $t.Padding=New-Object System.Windows.Forms.Padding(14,8,14,8)
    return $t
}
function Row-Pixels($t,[int]$height) {
    [void]$t.RowStyles.Add((New-Object System.Windows.Forms.RowStyle([System.Windows.Forms.SizeType]::Absolute,$height)))
}
function Row-Fill($t,[single]$pct=100) {
    [void]$t.RowStyles.Add((New-Object System.Windows.Forms.RowStyle([System.Windows.Forms.SizeType]::Percent,$pct)))
}
function New-Grid {
    $g=New-Object System.Windows.Forms.DataGridView
    $g.Dock='Fill';$g.ReadOnly=$true;$g.MultiSelect=$false
    $g.AllowUserToAddRows=$false;$g.AllowUserToDeleteRows=$false
    $g.AllowUserToResizeRows=$false;$g.RowHeadersVisible=$false
    $g.SelectionMode='FullRowSelect';$g.AutoSizeColumnsMode='Fill'
    $g.BackgroundColor=$script:white;$g.BorderStyle='None'
    $g.GridColor=[System.Drawing.Color]::FromArgb(229,237,239)
    $g.EnableHeadersVisualStyles=$false
    $g.ColumnHeadersDefaultCellStyle.BackColor=$script:navy
    $g.ColumnHeadersDefaultCellStyle.ForeColor=$script:white
    $g.ColumnHeadersDefaultCellStyle.Font=New-Object System.Drawing.Font('Segoe UI',10,[System.Drawing.FontStyle]::Bold)
    $g.ColumnHeadersHeight=37;$g.RowTemplate.Height=29
    $g.DefaultCellStyle.SelectionBackColor=[System.Drawing.Color]::FromArgb(211,236,233)
    $g.DefaultCellStyle.SelectionForeColor=$script:ink
    $g.AlternatingRowsDefaultCellStyle.BackColor=[System.Drawing.Color]::FromArgb(247,250,250)
    return $g
}
function New-Combo([int]$width=220) {
    $c=New-Object System.Windows.Forms.ComboBox
    $c.Width=$width;$c.DropDownStyle='DropDownList';$c.MaxDropDownItems=12
    return $c
}
function New-Number([decimal]$min,[decimal]$max,[decimal]$value,[int]$width=110) {
    $n=New-Object System.Windows.Forms.NumericUpDown
    $n.Minimum=$min;$n.Maximum=$max;$n.Value=$value;$n.Width=$width
    return $n
}

$form=New-Object System.Windows.Forms.Form
$form.Text='GarageFlow | Vehicle Repair Management'
$form.StartPosition='CenterScreen'
$form.Size=New-Object System.Drawing.Size(1260,820)
$form.MinimumSize=New-Object System.Drawing.Size(1100,750)
$form.Font=New-Object System.Drawing.Font('Segoe UI',10)
$form.BackColor=$script:light
$root=New-Layout 4
$root.Padding=New-Object System.Windows.Forms.Padding(0)
[void]$root.ColumnStyles.Add((New-Object System.Windows.Forms.ColumnStyle([System.Windows.Forms.SizeType]::Percent,100)))
Row-Pixels $root 88;Row-Pixels $root 90;Row-Fill $root;Row-Pixels $root 35
$form.Controls.Add($root)

$header=New-Object System.Windows.Forms.Panel
$header.Dock='Fill';$header.BackColor=$script:navy;$header.Margin=New-Object System.Windows.Forms.Padding(0)
$title=New-Label 'GarageFlow' 27 $true $script:white
$title.Location=New-Object System.Drawing.Point(24,10)
$subtitle=New-Label 'Vehicle repair management | Oracle PDB' 11 $false ([System.Drawing.Color]::FromArgb(177,202,212))
$subtitle.Location=New-Object System.Drawing.Point(27,53)
$identity=New-Label ('GF_EMP_TEST  /  '+$script:pdb) 10 $false ([System.Drawing.Color]::FromArgb(177,202,212))
$identity.AutoSize=$false;$identity.TextAlign='MiddleRight';$identity.Dock='Right';$identity.Width=500
$header.Controls.Add($title);$header.Controls.Add($subtitle);$header.Controls.Add($identity)
$root.Controls.Add($header,0,0)

$connection=New-Flow $true
$connection.BackColor=$script:white;$connection.Padding=New-Object System.Windows.Forms.Padding(15,8,10,5)
$hostBox=New-Text 165 253 'localhost'
$portBox=New-Text 65 5 '1521'
$passwordBox=New-Text 220 128
$passwordBox.UseSystemPasswordChar=$true
$connection.Controls.Add((New-Field 'Connection host' $hostBox 180))
$connection.Controls.Add((New-Field 'Port' $portBox 82))
$connection.Controls.Add((New-Field 'Employee password' $passwordBox 235))
$connectButton=New-Button 'Connect' 115
$disconnectButton=New-Button 'Disconnect' 100 'secondary'
$connectPanel=New-Object System.Windows.Forms.Panel;$connectPanel.Width=238;$connectPanel.Height=57
$connectButton.Location=New-Object System.Drawing.Point(3,18)
$disconnectButton.Location=New-Object System.Drawing.Point(124,18)
$connectPanel.Controls.Add($connectButton);$connectPanel.Controls.Add($disconnectButton)
$connection.Controls.Add($connectPanel)
$commitBox=New-Object System.Windows.Forms.CheckBox
$commitBox.Text='Save permanently';$commitBox.AutoSize=$true;$commitBox.Checked=$false
$modePanel=New-Object System.Windows.Forms.Panel;$modePanel.Width=220;$modePanel.Height=57
$modeLabel=New-Label 'Rehearsal (rollback)' 9 $false $script:muted
$modeLabel.Location=New-Object System.Drawing.Point(3,0);$commitBox.Location=New-Object System.Drawing.Point(3,23)
$modePanel.Controls.Add($modeLabel);$modePanel.Controls.Add($commitBox)
$connection.Controls.Add($modePanel)
$root.Controls.Add($connection,0,1)

$tabs=New-Object System.Windows.Forms.TabControl
$tabs.Dock='Fill';$tabs.Font=New-Object System.Drawing.Font('Segoe UI',11,[System.Drawing.FontStyle]::Regular)
$tabs.Padding=New-Object System.Drawing.Point(19,9)
$tabs.Margin=New-Object System.Windows.Forms.Padding(15,8,15,4)
$root.Controls.Add($tabs,0,2)
function New-Tab([string]$title) {
    $p=New-Object System.Windows.Forms.TabPage
    $p.Text=$title;$p.BackColor=$script:light
    [void]$tabs.TabPages.Add($p);return $p
}
$overviewTab=New-Tab 'Overview'
$vehicleTab=New-Tab 'Vehicles'
$faultTab=New-Tab 'Fault events'
$logTab=New-Tab 'Oracle activity'

# Overview: live counts, latest events and high-severity total.
$overview=New-Layout 5
Row-Pixels $overview 47;Row-Pixels $overview 110;Row-Pixels $overview 32
Row-Fill $overview 100;Row-Pixels $overview 36
[void]$overview.ColumnStyles.Add((New-Object System.Windows.Forms.ColumnStyle([System.Windows.Forms.SizeType]::Percent,100)))
$overviewTab.Controls.Add($overview)
$intro=New-Flow $false
$intro.Controls.Add((New-Label 'Service overview' 20 $true))
$refreshAll=New-Button 'Refresh overview' 155 'secondary';$intro.Controls.Add($refreshAll)
$overview.Controls.Add($intro,0,0)
$metrics=New-Layout 1 4;$metrics.Padding=New-Object System.Windows.Forms.Padding(0);Row-Fill $metrics
foreach($i in 1..4){[void]$metrics.ColumnStyles.Add((New-Object System.Windows.Forms.ColumnStyle([System.Windows.Forms.SizeType]::Percent,25)))}
function New-Metric([string]$name,[int]$column) {
    $panel=New-Object System.Windows.Forms.Panel
    $panel.Dock='Fill';$panel.BackColor=$script:white;$panel.Margin=New-Object System.Windows.Forms.Padding(4,3,10,6)
    $label=New-Label $name 10 $false $script:muted;$label.Location=New-Object System.Drawing.Point(16,12)
    $value=New-Label '--' 27 $true $script:teal;$value.Location=New-Object System.Drawing.Point(13,38)
    $panel.Controls.Add($label);$panel.Controls.Add($value);$metrics.Controls.Add($panel,$column,0)
    return $value
}
$vehicleCount=New-Metric 'Vehicles' 0
$faultCount=New-Metric 'Fault events' 1
$criticalCount=New-Metric 'High severity (4-5)' 2
$modelCount=New-Metric 'Vehicle models' 3
$overview.Controls.Add($metrics,0,1)
$overview.Controls.Add((New-Label 'Latest recorded faults' 14 $true),0,2)
$recentGrid=New-Grid
$overview.Controls.Add($recentGrid,0,3)
$overviewTip=New-Label 'Connect to load live Oracle data. Use the Vehicles and Fault events tabs to manage records.' 10 $false $script:muted
$overview.Controls.Add($overviewTip,0,4)

# Vehicle tab: selection + search, form fields, and read-only live table.
$vLayout=New-Layout 5
Row-Pixels $vLayout 47;Row-Pixels $vLayout 66;Row-Fill $vLayout;Row-Pixels $vLayout 66;Row-Pixels $vLayout 47
$vehicleTab.Controls.Add($vLayout)
$vTitle=New-Flow $false;$vTitle.Controls.Add((New-Label 'Vehicle records' 20 $true))
$vLayout.Controls.Add($vTitle,0,0)
$vSearch=New-Flow $false
$vehicleFilter=New-Text 250 25
$vSearch.Controls.Add((New-Field 'Exact vehicle ID (blank = first 100)' $vehicleFilter 267))
$vehicleFind=New-Button 'Search' 110;$vehicleReset=New-Button 'Show all' 110 'secondary'
$searchButtons=New-Object System.Windows.Forms.Panel;$searchButtons.Width=240;$searchButtons.Height=57
$vehicleFind.Location=New-Object System.Drawing.Point(3,18);$vehicleReset.Location=New-Object System.Drawing.Point(120,18)
$searchButtons.Controls.Add($vehicleFind);$searchButtons.Controls.Add($vehicleReset);$vSearch.Controls.Add($searchButtons)
$vLayout.Controls.Add($vSearch,0,1)
$vehicleGrid=New-Grid;$vLayout.Controls.Add($vehicleGrid,0,2)
$vFields=New-Flow $true
$vehicleId=New-Text 170 25
$modelBox=New-Combo 145
$ownerBox=New-Text 220 60
$routeBox=New-Text 220 60
$vFields.Controls.Add((New-Field 'Vehicle ID' $vehicleId 186))
$vFields.Controls.Add((New-Field 'Model ID' $modelBox 161))
$vFields.Controls.Add((New-Field 'Owner type' $ownerBox 236))
$vFields.Controls.Add((New-Field 'Primary route' $routeBox 236))
$vLayout.Controls.Add($vFields,0,3)
$vActions=New-Flow $false
$vehicleAdd=New-Button 'Register vehicle' 150
$vehicleUpdate=New-Button 'Update vehicle' 145
$vehicleDelete=New-Button 'Delete vehicle' 140 'danger'
$vehicleClear=New-Button 'Clear form' 105 'secondary'
foreach($b in @($vehicleAdd,$vehicleUpdate,$vehicleDelete,$vehicleClear)){$vActions.Controls.Add($b)}
$vLayout.Controls.Add($vActions,0,4)

# Fault event tab: filter, add event, correct severity and delete event safely.
$fLayout=New-Layout 6
Row-Pixels $fLayout 47;Row-Pixels $fLayout 65;Row-Fill $fLayout;Row-Pixels $fLayout 65;Row-Pixels $fLayout 65;Row-Pixels $fLayout 45
$faultTab.Controls.Add($fLayout)
$fTitle=New-Flow $false;$fTitle.Controls.Add((New-Label 'Fault events' 20 $true))
$fLayout.Controls.Add($fTitle,0,0)
$fSearch=New-Flow $true
$fVehicleFilter=New-Text 170 25
$fEventFilter=New-Text 170 20
$fSearch.Controls.Add((New-Field 'Vehicle ID (optional)' $fVehicleFilter 185))
$fSearch.Controls.Add((New-Field 'Event ID (optional)' $fEventFilter 185))
$faultFind=New-Button 'Search' 100
$faultReset=New-Button 'Latest 100' 115 'secondary'
$fB=New-Object System.Windows.Forms.Panel;$fB.Width=240;$fB.Height=57
$faultFind.Location=New-Object System.Drawing.Point(3,18);$faultReset.Location=New-Object System.Drawing.Point(112,18)
$fB.Controls.Add($faultFind);$fB.Controls.Add($faultReset);$fSearch.Controls.Add($fB)
$fCountLabel=New-Label 'Latest 100 records' 10 $false $script:muted
$fCountLabel.Margin=New-Object System.Windows.Forms.Padding(8,26,6,0)
$fSearch.Controls.Add($fCountLabel)
$fLayout.Controls.Add($fSearch,0,1)
$faultGrid=New-Grid;$fLayout.Controls.Add($faultGrid,0,2)

$fFields1=New-Flow $true
$eventId=New-Text 170 20
$eventVehicle=New-Text 170 25
$faultType=New-Combo 280
$eventDate=New-Object System.Windows.Forms.DateTimePicker
$eventDate.Format='Custom';$eventDate.CustomFormat='yyyy-MM-dd';$eventDate.Width=112
$fFields1.Controls.Add((New-Field 'Event ID' $eventId 185))
$fFields1.Controls.Add((New-Field 'Vehicle ID' $eventVehicle 185))
$fFields1.Controls.Add((New-Field 'Fault type' $faultType 295))
$fFields1.Controls.Add((New-Field 'Occurrence date' $eventDate 130))
$fLayout.Controls.Add($fFields1,0,3)
$fFields2=New-Flow $true
$mileage=New-Number 0 9999999999 0 135
$severity=New-Number 1 5 3 82
$difficulty=New-Number 1 5 3 85
$compound=New-Object System.Windows.Forms.CheckBox;$compound.Text='Compound fault';$compound.AutoSize=$true
$fFields2.Controls.Add((New-Field 'Mileage (km)' $mileage 150))
$fFields2.Controls.Add((New-Field 'Severity (1-5)' $severity 120))
$fFields2.Controls.Add((New-Field 'Difficulty (1-5)' $difficulty 120))
$fFields2.Controls.Add((New-Field 'Additional flag' $compound 165))
$newIdButton=New-Button 'Generate event ID' 160 'secondary'
$idPanel=New-Object System.Windows.Forms.Panel;$idPanel.Width=175;$idPanel.Height=57
$newIdButton.Location=New-Object System.Drawing.Point(3,18);$idPanel.Controls.Add($newIdButton)
$fFields2.Controls.Add($idPanel)
$fLayout.Controls.Add($fFields2,0,4)
$fActions=New-Flow $false
$faultAdd=New-Button 'Record fault' 140
$faultUpdate=New-Button 'Update severity' 145
$faultDelete=New-Button 'Delete event' 130 'danger'
$faultClear=New-Button 'Clear form' 105 'secondary'
foreach($b in @($faultAdd,$faultUpdate,$faultDelete,$faultClear)){$fActions.Controls.Add($b)}
$fLayout.Controls.Add($fActions,0,5)

$logLayout=New-Layout 2
Row-Pixels $logLayout 43;Row-Fill $logLayout
$logTab.Controls.Add($logLayout)
$logHead=New-Flow $false;$logHead.Controls.Add((New-Label 'Oracle activity' 18 $true))
$logClear=New-Button 'Clear activity' 130 'secondary';$logHead.Controls.Add($logClear)
$logLayout.Controls.Add($logHead,0,0)
$logBox=New-Object System.Windows.Forms.TextBox
$logBox.Dock='Fill';$logBox.Multiline=$true;$logBox.ReadOnly=$true
$logBox.WordWrap=$false;$logBox.ScrollBars='Both'
$logBox.Font=New-Object System.Drawing.Font('Consolas',10)
$logLayout.Controls.Add($logBox,0,1)
$status=New-Label 'Disconnected | Enter your existing employee password.' 10 $false $script:muted
$status.AutoSize=$false;$status.TextAlign='MiddleLeft';$status.Dock='Fill'
$status.Margin=New-Object System.Windows.Forms.Padding(20,0,8,3)
$root.Controls.Add($status,0,3)

# SQL*Plus: credentials in redirected stdin only. Server, IDs and numbers are
# validated; text literals are single-line ASCII and safely quoted before binding.
function Assert-Id([string]$value,[int]$limit,[string]$label,[bool]$optional=$false) {
    $v=$value.Trim()
    if($optional -and $v -eq ''){return ''}
    $pattern='^[A-Za-z0-9_-]{1,'+$limit+'}$'
    if($v -notmatch $pattern){throw "$label must contain 1-$limit letters, digits, underscore or hyphen."}
    return $v
}
function Sql-Literal([string]$value,[int]$limit,[string]$label) {
    $v=$value.Trim()
    if($v.Length -lt 1 -or $v.Length -gt $limit -or $v -notmatch '^[A-Za-z0-9 _.,()/''&-]+$') {
        throw "$label requires 1-$limit English letters, digits, spaces or ordinary punctuation."
    }
    return ("'"+$v.Replace("'","''")+"'")
}
function Invoke-Oracle([string]$sql) {
    $serverName=$hostBox.Text.Trim();$port=$portBox.Text.Trim();$credential=$passwordBox.Text
    if($serverName -notmatch '^[A-Za-z0-9.-]+$' -or $port -notmatch '^[0-9]{1,5}$' -or [int]$port -lt 1 -or [int]$port -gt 65535){
        throw 'Enter a valid host and port.'
    }
    if($credential -notmatch '^[A-Za-z0-9_!#$%+=-]{1,128}$'){
        throw 'Enter your local employee password (letters, numbers, or _!#$%+=- supported by this launcher).'
    }
    $connect='CONNECT GF_EMP_TEST/"'+$credential+'"@//'+$serverName+':'+$port+'/'+$script:pdb
    $guard=@'
SET SERVEROUTPUT ON SIZE UNLIMITED
SET LINESIZE 240
SET PAGESIZE 50000
SET FEEDBACK OFF
SET HEADING ON
SET VERIFY OFF
SET DEFINE OFF
SET ECHO OFF
SET SQLBLANKLINES ON
BEGIN
    IF SYS_CONTEXT('USERENV','SESSION_USER') <> 'GF_EMP_TEST'
       OR SYS_CONTEXT('USERENV','CON_NAME') <> 'I_20252SEN031_CREDO_GF_DB' THEN
       RAISE_APPLICATION_ERROR(-20100,'Unexpected Oracle user or PDB.');
    END IF;
END;
/
'@
    $psi=New-Object System.Diagnostics.ProcessStartInfo
    $psi.FileName=$script:sqlplus.Source;$psi.Arguments='-L -S /nolog'
    $psi.UseShellExecute=$false;$psi.CreateNoWindow=$true
    $psi.RedirectStandardInput=$true;$psi.RedirectStandardOutput=$true;$psi.RedirectStandardError=$true
    $proc=New-Object System.Diagnostics.Process;$proc.StartInfo=$psi
    try {
        if(-not $proc.Start()){throw 'Unable to start SQL*Plus.'}
        $stdout=$proc.StandardOutput.ReadToEndAsync();$stderr=$proc.StandardError.ReadToEndAsync()
        $proc.StandardInput.WriteLine('SET ECHO OFF')
        $proc.StandardInput.WriteLine('SET DEFINE OFF')
        $proc.StandardInput.WriteLine('WHENEVER OSERROR EXIT FAILURE ROLLBACK')
        $proc.StandardInput.WriteLine('WHENEVER SQLERROR EXIT FAILURE ROLLBACK')
        $proc.StandardInput.WriteLine($connect)
        $proc.StandardInput.WriteLine($guard)
        $proc.StandardInput.WriteLine($sql)
        $proc.StandardInput.WriteLine('EXIT SUCCESS ROLLBACK')
        $proc.StandardInput.Close()
        if(-not $proc.WaitForExit(30000)){$proc.Kill();throw 'Oracle operation timed out. Check the listener and PDB. If Permanent mode was on, verify the record before retrying.'}
        $result=$stdout.GetAwaiter().GetResult()+"`r`n"+$stderr.GetAwaiter().GetResult()
        $ok=($proc.ExitCode -eq 0 -and $result -notmatch '(?im)^\s*(ORA-|SP2-|TNS-|ERROR:)')
        # Do not display a connection command if a local SQL*Plus setup echoes it.
        $result=$result -replace '(?im)^.*CONNECT\s+GF_EMP_TEST/[^\r\n]*','[connection command redacted]'
        if(-not $ok){throw ($result.Replace($credential,'[redacted]').Trim())}
        return $result
    } finally {
        $connect=$null;$credential=$null;$proc.Dispose()
    }
}

# A unique marker delimits each SQL*Plus CSV result. No generated/sample data.
function Csv-Query([string]$sql) {
    return @"
SET MARKUP CSV ON DELIMITER , QUOTE ON
PROMPT __GF_CSV_BEGIN__
$sql
PROMPT __GF_CSV_END__
SET MARKUP CSV OFF
"@
}
function Read-Table([string]$raw,[string[]]$columns) {
    $t=New-Object System.Data.DataTable
    foreach($name in $columns){[void]$t.Columns.Add($name,[string])}
    $m=[regex]::Match($raw,'(?ms)^__GF_CSV_BEGIN__\s*\r?\n(.*?)^__GF_CSV_END__\s*$')
    if(-not $m.Success){throw 'SQL*Plus did not return the expected CSV section. Check that SQL*Plus 21c is being used.'}
    $csv=$m.Groups[1].Value.Trim()
    if($csv -eq '' -or $csv -match '^no rows selected\.?$'){return ,$t}
    $reader=New-Object System.IO.StringReader($csv)
    $parser=New-Object Microsoft.VisualBasic.FileIO.TextFieldParser($reader)
    $parser.TextFieldType=[Microsoft.VisualBasic.FileIO.FieldType]::Delimited
    $parser.SetDelimiters(',');$parser.HasFieldsEnclosedInQuotes=$true
    try {
        if($parser.EndOfData){return ,$t}
        $head=$parser.ReadFields()
        if($head.Count -ne $columns.Count){throw 'Unexpected Oracle column count.'}
        for($i=0;$i -lt $columns.Count;$i++){
            if($head[$i].Trim() -ne $columns[$i]){throw ('Unexpected Oracle column: '+$head[$i])}
        }
        while(-not $parser.EndOfData){
            $fields=$parser.ReadFields()
            if($fields.Count -ne $columns.Count){throw 'Unexpected Oracle row format.'}
            $row=$t.NewRow()
            for($i=0;$i -lt $columns.Count;$i++){$row[$i]=[string]$fields[$i]}
            [void]$t.Rows.Add($row)
        }
        return ,$t
    } finally {$parser.Dispose();$reader.Dispose()}
}
function Get-Table([string]$sql,[string[]]$columns) {
    $raw=Invoke-Oracle (Csv-Query $sql)
    return ,(Read-Table $raw $columns)
}
function Bind-Grid($grid,$table) {
    $grid.DataSource=$null;$grid.DataSource=$table
    foreach($column in $grid.Columns){
        $column.HeaderText=$column.Name.Replace('_',' ')
        $column.MinimumWidth=65
        if($column.Name -eq 'FAULT_NAME'){$column.FillWeight=230}
        elseif($column.Name -in @('VEHICLE_ID','EVENT_ID','OWNER_TYPE','PRIMARY_ROUTE')){$column.FillWeight=150}
        elseif($column.Name -in @('SEVERITY','DIFFICULTY','IS_COMPOUND','FAULT_ID')){$column.FillWeight=75}
        else{$column.FillWeight=100}
    }
    $grid.ClearSelection()
    $grid.CurrentCell=$null
}
function Append-Log([string]$message,[string]$detail='') {
    $line=(Get-Date -Format 'yyyy-MM-dd HH:mm:ss')+' | '+$message
    if($detail){$line+="`r`n"+$detail.Trim()}
    $script:logText=$line+"`r`n"+('-'*75)+"`r`n"+$script:logText
    if($script:logText.Length -gt 120000){$script:logText=$script:logText.Substring(0,120000)}
    $logBox.Text=$script:logText
}
function Set-ConnectionState([bool]$connected) {
    $script:connected=$connected
    $hostBox.Enabled=-not $connected;$portBox.Enabled=-not $connected;$passwordBox.Enabled=-not $connected
    $connectButton.Enabled=-not $connected;$disconnectButton.Enabled=$connected
    $commitBox.Enabled=$connected
    $overviewTab.Enabled=$connected;$vehicleTab.Enabled=$connected;$faultTab.Enabled=$connected
    if(-not $connected){$commitBox.Checked=$false}
}
function Run-Action([string]$name,[scriptblock]$action,[bool]$requiresConnection=$true) {
    if($script:busy){return}
    if($requiresConnection -and -not $script:connected){$status.Text='Connect to Oracle first.';return}
    $script:busy=$true;$form.UseWaitCursor=$true;$connection.Enabled=$false;$tabs.Enabled=$false
    $status.ForeColor=$script:teal;$status.Text=$name+'...';$status.Refresh()
    try {
        & $action
    } catch {
        $errorText=$_.Exception.Message
        if($errorText -match 'ORA-02292'){$errorText='This vehicle has fault history. Oracle prevents deleting it to preserve related records.'+"
"+$errorText}
        $status.ForeColor=$script:danger
        $status.Text='Operation failed. Read the Oracle activity tab for details.'
        Append-Log $name $errorText
        $tabs.SelectedTab=$logTab
        [void][System.Windows.Forms.MessageBox]::Show($errorText,'GarageFlow - Oracle response','OK','Warning')
    } finally {
        $script:busy=$false;$form.UseWaitCursor=$false;$connection.Enabled=$true;$tabs.Enabled=$true
    }
}

function Load-Lookups {
    $models=Get-Table 'SELECT model_id AS MODEL_ID FROM credo_admin.vehicle_model ORDER BY model_id;' @('MODEL_ID')
    $types=Get-Table 'SELECT fault_id AS FAULT_ID, fault_name AS FAULT_NAME FROM credo_admin.fault_type ORDER BY fault_name,fault_id;' @('FAULT_ID','FAULT_NAME')
    $modelBox.Items.Clear();$faultType.Items.Clear()
    foreach($row in $models.Rows){[void]$modelBox.Items.Add([string]$row.MODEL_ID)}
    foreach($row in $types.Rows){[void]$faultType.Items.Add(([string]$row.FAULT_ID+' | '+[string]$row.FAULT_NAME))}
    $modelBox.SelectedIndex=-1;$faultType.SelectedIndex=-1
}
function Load-Overview {
    $statsSql=@'
SELECT (SELECT COUNT(*) FROM credo_admin.vehicle) AS VEHICLES,
       (SELECT COUNT(*) FROM credo_admin.fault_event) AS FAULTS,
       (SELECT COUNT(*) FROM credo_admin.fault_event WHERE severity IN (4,5)) AS HIGH_SEVERITY,
       (SELECT COUNT(*) FROM credo_admin.vehicle_model) AS MODELS
FROM dual;
'@
    $stats=Get-Table $statsSql @('VEHICLES','FAULTS','HIGH_SEVERITY','MODELS')
    if($stats.Rows.Count -ne 1){throw 'Oracle dashboard totals are unavailable.'}
    $vehicleCount.Text=([long]$stats.Rows[0].VEHICLES).ToString('N0')
    $faultCount.Text=([long]$stats.Rows[0].FAULTS).ToString('N0')
    $criticalCount.Text=([long]$stats.Rows[0].HIGH_SEVERITY).ToString('N0')
    $modelCount.Text=([long]$stats.Rows[0].MODELS).ToString('N0')
    $recentSql=@'
SELECT f.event_id AS EVENT_ID,f.vehicle_id AS VEHICLE_ID,t.fault_name AS FAULT_NAME,
       TO_CHAR(f.occurrence_date,'YYYY-MM-DD') AS OCCURRED,f.severity AS SEVERITY
FROM credo_admin.fault_event f
JOIN credo_admin.fault_type t ON t.fault_id=f.fault_id
ORDER BY f.occurrence_date DESC,f.event_id
FETCH FIRST 20 ROWS ONLY;
'@
    $recent=Get-Table $recentSql @('EVENT_ID','VEHICLE_ID','FAULT_NAME','OCCURRED','SEVERITY')
    Bind-Grid $recentGrid $recent
    $overviewTip.Text='Live Oracle data | '+(Get-Date -Format 'yyyy-MM-dd HH:mm:ss')+' | Latest 20 fault events.'
}
function Load-Vehicles {
    $id=Assert-Id $vehicleFilter.Text 25 'Search vehicle ID' $true
    $query=@"
VARIABLE gf_vehicle VARCHAR2(25)
EXEC :gf_vehicle := '$id';
SELECT vehicle_id AS VEHICLE_ID,model_id AS MODEL_ID,owner_type AS OWNER_TYPE,primary_route AS PRIMARY_ROUTE
FROM credo_admin.vehicle
WHERE (:gf_vehicle IS NULL OR vehicle_id=:gf_vehicle)
ORDER BY vehicle_id FETCH FIRST 100 ROWS ONLY;
"@
    # Put SQL*Plus bind setup before CSV output.
    $start=$query.IndexOf('SELECT ')
    $raw=Invoke-Oracle ($query.Substring(0,$start)+(Csv-Query $query.Substring($start)))
    $table=Read-Table $raw @('VEHICLE_ID','MODEL_ID','OWNER_TYPE','PRIMARY_ROUTE')
    Bind-Grid $vehicleGrid $table
    $status.Text=('Vehicles loaded: '+$table.Rows.Count+' (maximum 100).')
}
function Load-Faults {
    $v=Assert-Id $fVehicleFilter.Text 25 'Vehicle filter' $true
    $e=Assert-Id $fEventFilter.Text 20 'Event filter' $true
    $setup=@"
VARIABLE gf_vehicle VARCHAR2(25)
VARIABLE gf_event VARCHAR2(20)
EXEC :gf_vehicle := '$v';
EXEC :gf_event := '$e';
"@
    $q=@'
SELECT f.event_id AS EVENT_ID,f.vehicle_id AS VEHICLE_ID,f.fault_id AS FAULT_ID,
       t.fault_name AS FAULT_NAME,TO_CHAR(f.occurrence_date,'YYYY-MM-DD') AS OCCURRED,
       f.mileage_at_fault AS MILEAGE,f.severity AS SEVERITY,f.difficulty AS DIFFICULTY,
       f.is_compound AS IS_COMPOUND
FROM credo_admin.fault_event f
JOIN credo_admin.fault_type t ON t.fault_id=f.fault_id
WHERE (:gf_vehicle IS NULL OR f.vehicle_id=:gf_vehicle)
  AND (:gf_event IS NULL OR f.event_id=:gf_event)
ORDER BY f.occurrence_date DESC,f.event_id FETCH FIRST 100 ROWS ONLY;
'@
    $raw=Invoke-Oracle ($setup+"`r`n"+(Csv-Query $q))
    $table=Read-Table $raw @('EVENT_ID','VEHICLE_ID','FAULT_ID','FAULT_NAME','OCCURRED','MILEAGE','SEVERITY','DIFFICULTY','IS_COMPOUND')
    Bind-Grid $faultGrid $table
    $fCountLabel.Text=([string]$table.Rows.Count+' shown')
    if($v){
        $countSql=@"
VARIABLE gf_vehicle VARCHAR2(25)
EXEC :gf_vehicle := '$v';
SELECT credo_admin.fn_vehicle_fault_count(vehicle_id) AS FAULT_COUNT
FROM credo_admin.vehicle WHERE vehicle_id=:gf_vehicle;
"@
        $start=$countSql.IndexOf('SELECT ')
        $raw=Invoke-Oracle ($countSql.Substring(0,$start)+(Csv-Query $countSql.Substring($start)))
        $ct=Read-Table $raw @('FAULT_COUNT')
        if($ct.Rows.Count -eq 1){$fCountLabel.Text=([string]$table.Rows.Count+' shown | '+[string]$ct.Rows[0].FAULT_COUNT+' total for vehicle')}
    }
    $status.Text='Fault records loaded from Oracle.'
}

# Each write uses exact primary-key predicates, then a deliberate COMMIT or ROLLBACK.
# Triggers remain enabled and enforce the real calendar; no simulated date access.
function Write-Record([string]$caption,[string]$target,[string]$sql,[string]$tableName) {
    $permanent=$commitBox.Checked
    if($permanent){
        $answer=[System.Windows.Forms.MessageBox]::Show(('Permanently '+$caption.ToLower()+' '+$target+' in the live database? This cannot be undone here.'),'Confirm database change','YesNo','Warning')
        if($answer -ne [System.Windows.Forms.DialogResult]::Yes){$status.Text='Cancelled. No change made.';return}
        $transaction='COMMIT;'
    }else{$transaction='ROLLBACK;'}
    $raw=Invoke-Oracle ($sql+"`r`n"+$transaction)
    $mode='Rehearsal succeeded; rolled back.'
    if($permanent){$mode='Success; change committed.'}
    Append-Log ($caption+' '+$target+' | '+$mode) $raw
    # The operation already finished. Report refresh errors independently.
    try {
        if($tableName -eq 'vehicle'){Load-Vehicles}else{Load-Faults}
        Load-Overview
    }catch{Append-Log 'Refresh failed after database operation' $_.Exception.Message}
    $status.ForeColor=$script:teal;$status.Text=$mode+' '+$target
    [void][System.Windows.Forms.MessageBox]::Show(($mode+"`r`n"+$target),'GarageFlow','OK','Information')
}
function Clear-VehicleForm {
    $vehicleId.Clear();$ownerBox.Clear();$routeBox.Clear();$modelBox.SelectedIndex=-1
    $vehicleGrid.ClearSelection();$vehicleGrid.CurrentCell=$null
}
function Clear-FaultForm {
    $eventId.Clear();$eventVehicle.Clear();$faultType.SelectedIndex=-1
    $eventDate.Value=[DateTime]::Today;$mileage.Value=0;$severity.Value=3;$difficulty.Value=3;$compound.Checked=$false
    $faultGrid.ClearSelection();$faultGrid.CurrentCell=$null
}
function Selected-FaultId {
    if($faultType.SelectedIndex -lt 0){throw 'Choose an existing fault type.'}
    $id=([string]$faultType.SelectedItem -split ' \| ',2)[0]
    return (Assert-Id $id 5 'Fault ID')
}
function Set-FaultSelection([string]$id) {
    $faultType.SelectedIndex=-1
    for($i=0;$i -lt $faultType.Items.Count;$i++){
        if(([string]$faultType.Items[$i] -split ' \| ',2)[0] -ceq $id){$faultType.SelectedIndex=$i;break}
    }
}
$vehicleGrid.Add_CellClick({
    param($sender,$e)
    if($e.RowIndex -lt 0 -or $e.RowIndex -ge $vehicleGrid.Rows.Count){return}
    $row=$vehicleGrid.Rows[$e.RowIndex]
    $vehicleId.Text=[string]$row.Cells['VEHICLE_ID'].Value
    $modelBox.SelectedIndex=$modelBox.Items.IndexOf([string]$row.Cells['MODEL_ID'].Value)
    $ownerBox.Text=[string]$row.Cells['OWNER_TYPE'].Value
    $routeBox.Text=[string]$row.Cells['PRIMARY_ROUTE'].Value
})
$faultGrid.Add_CellClick({
    param($sender,$e)
    if($e.RowIndex -lt 0 -or $e.RowIndex -ge $faultGrid.Rows.Count){return}
    $row=$faultGrid.Rows[$e.RowIndex]
    $eventId.Text=[string]$row.Cells['EVENT_ID'].Value
    $eventVehicle.Text=[string]$row.Cells['VEHICLE_ID'].Value
    Set-FaultSelection ([string]$row.Cells['FAULT_ID'].Value)
    $eventDate.Value=[DateTime]::ParseExact([string]$row.Cells['OCCURRED'].Value,'yyyy-MM-dd',[System.Globalization.CultureInfo]::InvariantCulture)
    $mileage.Value=[decimal]$row.Cells['MILEAGE'].Value
    $severity.Value=[decimal]$row.Cells['SEVERITY'].Value
    $difficulty.Value=[decimal]$row.Cells['DIFFICULTY'].Value
    $compound.Checked=([string]$row.Cells['IS_COMPOUND'].Value -eq '1')
})
$connectButton.Add_Click({
    Run-Action 'Connecting to GarageFlow' {
        $sessionSql="SELECT SYS_CONTEXT('USERENV','SESSION_USER') AS SESSION_USER, SYS_CONTEXT('USERENV','CON_NAME') AS PDB_NAME FROM dual;"
        $session=Get-Table $sessionSql @('SESSION_USER','PDB_NAME')
        if($session.Rows.Count -ne 1){throw 'Oracle session verification failed.'}
        $actualUser=[string]$session.Rows[0].SESSION_USER
        $actualPdb=[string]$session.Rows[0].PDB_NAME
        $identity.Text=$actualUser+'  /  '+$actualPdb
        Load-Lookups
        Load-Overview
        Load-Vehicles
        Load-Faults
        Set-ConnectionState $true
        Append-Log 'Connected' ('SESSION_USER: '+$actualUser+' | PDB: '+$actualPdb)
        $status.Text='Connected to live Oracle | Rehearsal mode is on.'
        $tabs.SelectedTab=$overviewTab
    } $false
})
$disconnectButton.Add_Click({
    Set-ConnectionState $false;$passwordBox.Clear()
    foreach($g in @($vehicleGrid,$faultGrid,$recentGrid)){$g.DataSource=$null}
    foreach($l in @($vehicleCount,$faultCount,$criticalCount,$modelCount)){$l.Text='--'}
    Clear-VehicleForm;Clear-FaultForm
    $modelBox.Items.Clear();$faultType.Items.Clear()
    $status.Text='Disconnected. Enter employee credentials to continue.'
    Append-Log 'Disconnected'
})
$refreshAll.Add_Click({Run-Action 'Refreshing overview' {Load-Overview;Append-Log 'Overview refreshed';$status.Text='Live overview refreshed.'}})
$vehicleFind.Add_Click({Run-Action 'Searching vehicles' {Load-Vehicles;Append-Log 'Vehicle query completed'}})
$vehicleReset.Add_Click({$vehicleFilter.Clear();Run-Action 'Loading vehicles' {Load-Vehicles}})
$faultFind.Add_Click({Run-Action 'Searching fault records' {Load-Faults;Append-Log 'Fault query completed'}})
$faultReset.Add_Click({$fVehicleFilter.Clear();$fEventFilter.Clear();Run-Action 'Loading fault records' {Load-Faults}})
$vehicleClear.Add_Click({Clear-VehicleForm})
$faultClear.Add_Click({Clear-FaultForm})
$newIdButton.Add_Click({$eventId.Text='GF_'+[Guid]::NewGuid().ToString('N').Substring(0,15).ToUpperInvariant()})
$logClear.Add_Click({$script:logText='';$logBox.Clear()})
$commitBox.Add_CheckedChanged({
    if($commitBox.Checked){$modeLabel.Text='Permanent (confirm first)';$status.Text='Permanent mode: every change requires confirmation.';$status.ForeColor=$script:danger}
    else{$modeLabel.Text='Rehearsal (rollback)';$status.Text='Rehearsal mode: database changes will be rolled back.';$status.ForeColor=$script:teal}
})

$vehicleAdd.Add_Click({
    Run-Action 'Registering vehicle' {
        $id=Assert-Id $vehicleId.Text 25 'Vehicle ID'
        $model=Assert-Id ([string]$modelBox.SelectedItem) 20 'Model ID'
        $owner=Sql-Literal $ownerBox.Text 60 'Owner type'
        $route=Sql-Literal $routeBox.Text 60 'Primary route'
        $sql=@"
VARIABLE gf_id VARCHAR2(25)
VARIABLE gf_model VARCHAR2(20)
VARIABLE gf_owner VARCHAR2(60)
VARIABLE gf_route VARCHAR2(60)
VARIABLE gf_saved VARCHAR2(25)
EXEC :gf_id := '$id';
EXEC :gf_model := '$model';
EXEC :gf_owner := $owner;
EXEC :gf_route := $route;
EXEC credo_admin.pr_register_vehicle(:gf_id,:gf_model,:gf_owner,:gf_route,:gf_saved);
PRINT gf_saved
"@
        Write-Record 'Register vehicle' $id $sql 'vehicle'
    }
})
$vehicleUpdate.Add_Click({
    Run-Action 'Updating vehicle' {
        $id=Assert-Id $vehicleId.Text 25 'Vehicle ID'
        $model=Assert-Id ([string]$modelBox.SelectedItem) 20 'Model ID'
        $owner=Sql-Literal $ownerBox.Text 60 'Owner type'
        $route=Sql-Literal $routeBox.Text 60 'Primary route'
        $sql=@"
VARIABLE gf_id VARCHAR2(25)
VARIABLE gf_model VARCHAR2(20)
VARIABLE gf_owner VARCHAR2(60)
VARIABLE gf_route VARCHAR2(60)
EXEC :gf_id := '$id';
EXEC :gf_model := '$model';
EXEC :gf_owner := $owner;
EXEC :gf_route := $route;
BEGIN
    UPDATE credo_admin.vehicle SET model_id=:gf_model,owner_type=:gf_owner,primary_route=:gf_route
    WHERE vehicle_id=:gf_id;
    IF SQL%ROWCOUNT <> 1 THEN RAISE_APPLICATION_ERROR(-20024,'Vehicle ID not found.'); END IF;
    DBMS_OUTPUT.PUT_LINE('Vehicle updated: '||:gf_id);
END;
/
"@
        Write-Record 'Update vehicle' $id $sql 'vehicle'
    }
})
$vehicleDelete.Add_Click({
    Run-Action 'Deleting vehicle' {
        $id=Assert-Id $vehicleId.Text 25 'Vehicle ID'
        # No cascade is introduced. Oracle FK blocks vehicles with fault history.
        $sql=@"
VARIABLE gf_id VARCHAR2(25)
EXEC :gf_id := '$id';
BEGIN
    DELETE FROM credo_admin.vehicle WHERE vehicle_id=:gf_id;
    IF SQL%ROWCOUNT <> 1 THEN RAISE_APPLICATION_ERROR(-20024,'Vehicle ID not found.'); END IF;
    DBMS_OUTPUT.PUT_LINE('Vehicle deleted: '||:gf_id);
END;
/
"@
        Write-Record 'Delete vehicle' $id $sql 'vehicle'
    }
})
$faultAdd.Add_Click({
    Run-Action 'Recording fault' {
        $id=Assert-Id $eventId.Text 20 'Event ID'
        $v=Assert-Id $eventVehicle.Text 25 'Vehicle ID'
        $f=Selected-FaultId
        $date=$eventDate.Value.ToString('yyyy-MM-dd',[System.Globalization.CultureInfo]::InvariantCulture)
        $m=$mileage.Value.ToString('0',[System.Globalization.CultureInfo]::InvariantCulture)
        $s=[int]$severity.Value;$d=[int]$difficulty.Value;$c=0
        if($compound.Checked){$c=1}
        $sql=@"
VARIABLE gf_event VARCHAR2(20)
VARIABLE gf_vehicle VARCHAR2(25)
VARIABLE gf_fault VARCHAR2(5)
VARIABLE gf_saved VARCHAR2(20)
EXEC :gf_event := '$id';
EXEC :gf_vehicle := '$v';
EXEC :gf_fault := '$f';
BEGIN
    credo_admin.pr_record_fault(:gf_event,:gf_vehicle,:gf_fault,DATE '$date',$m,$s,$d,$c,:gf_saved);
END;
/
PRINT gf_saved
"@
        Write-Record 'Record fault' $id $sql 'fault'
    }
})
$faultUpdate.Add_Click({
    Run-Action 'Updating fault severity' {
        $id=Assert-Id $eventId.Text 20 'Event ID';$s=[int]$severity.Value
        $sql=@"
VARIABLE gf_event VARCHAR2(20)
VARIABLE gf_severity NUMBER
EXEC :gf_event := '$id';
EXEC :gf_severity := $s;
EXEC credo_admin.pr_update_fault_severity(:gf_event,:gf_severity);
PRINT gf_severity
SELECT event_id,severity AS new_severity FROM credo_admin.fault_event WHERE event_id=:gf_event;
"@
        Write-Record 'Update severity' $id $sql 'fault'
    }
})
$faultDelete.Add_Click({
    Run-Action 'Deleting fault event' {
        $id=Assert-Id $eventId.Text 20 'Event ID'
        $sql=@"
VARIABLE gf_event VARCHAR2(20)
EXEC :gf_event := '$id';
BEGIN
    DELETE FROM credo_admin.fault_event WHERE event_id=:gf_event;
    IF SQL%ROWCOUNT <> 1 THEN RAISE_APPLICATION_ERROR(-20024,'Event ID not found.'); END IF;
    DBMS_OUTPUT.PUT_LINE('Fault deleted: '||:gf_event);
END;
/
"@
        Write-Record 'Delete fault event' $id $sql 'fault'
    }
})
$form.Add_FormClosed({$passwordBox.Clear()})
Set-ConnectionState $false
[void]$form.ShowDialog()
