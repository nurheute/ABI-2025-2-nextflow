nextflow.enable.dsl=2
process downloadFile {
    publishDir "${projectDir}/output", mode: "copy", overwrite: true
    output:
    path "mysequences.fasta"
    """
    wget https://tinyurl.com/cqbatch1 -O mysequences.fasta
    """
}


process countSeqs {
    publishDir "${projectDir}/output", mode: "copy", overwrite: true 
    input:
    path inputfile
    output:
    path "numseqs.txt"
    
    """
    grep ">" ${inputfile} | wc -l > numseqs.txt
    """
}

process getFirstSeq {
    publishDir "${projectDir}/output", mode: "copy", overwrite: true 
    input:
    path inputfile
    output:
    path "firstSeq.fasta"
    """
    head -n 2 ${inputfile} > firstSeq.fasta
    """
}

process splitFasta {
    publishDir "${projectDir}/output", mode: "copy", overwrite: true 
    input:
    path inputfile
    output:
    path "split_*.fasta"
    """
    split -1 2 -d --additional-suffix.fasta ${inputfile} split_
    """
}

process countBases{
    publishDir params.out, mode: "copy", overwrite: true
    input:
    path inputfile
    output:
    path "${inputfile.getSimpleName()}_basecount.txt"
    """
    tail -n 1 | ${inputfile} | wc -m > ${inputfile.getSimpleName()}_basecount.txt
    """
}

workflow {
    downloadChannel = downloadFile()
    countSeqs(downloadChannel)
    getFirstSeq(downloadChannel) 
    splitFasta(downloadChannel)
    c_split = splitFasta(downloadChannel)
    c_split.view()
    c_split_flat = c_split.flatten()
    c_split_flat.view()
    countBases(c_split_flat) 
}


